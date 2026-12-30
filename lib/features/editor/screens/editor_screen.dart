import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:highlight/languages/python.dart';
import 'package:highlight/languages/javascript.dart';
import 'package:highlight/languages/cpp.dart';
import 'package:highlight/languages/java.dart';
import 'package:highlight/languages/dart.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/socket_service.dart';
import '../../../core/services/pad_service.dart';
import '../../../core/services/execution_service.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/ui.dart';
import '../../../core/utils/slug_generator.dart';
import '../../../core/widgets/app_button.dart';
import '../../auth/widgets/auth_sheet.dart';
import '../../collaborator/models/collaborator_model.dart';
import '../../collaborator/widgets/avatar_group.dart';
import '../../collaborator/widgets/collab_panel.dart';
import '../../collaborator/widgets/permission_badge.dart';
import '../../lock/models/pad_lock.dart';
import '../../lock/widgets/lock_banner.dart';
import '../../lock/widgets/lock_control.dart';
import '../../lock/widgets/lock_duration_sheet.dart';
import '../../share/widgets/share_drawer.dart';
import '../../settings/widgets/settings_sheet.dart';
import '../widgets/language_bar.dart';
import '../widgets/code_editor_widget.dart';
import '../widgets/editor_status_bar.dart';
import '../widgets/mobile_panel.dart';
import '../widgets/remote_cursors_layer.dart';
import '../widgets/pad_title.dart';

class EditorScreen extends StatefulWidget {
  final String padSlug;

  const EditorScreen({super.key, required this.padSlug});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  static const _palette = [
    '#7EB8F7',
    '#C792EA',
    '#7EE8A2',
    '#FFB86C',
    '#FF79C6',
    '#8BE9FD',
    '#F1FA8C',
    '#FF8A80',
  ];

  late final String _myColor = _palette[Random().nextInt(_palette.length)];
  late final String _guestName = 'Guest ${1000 + Random().nextInt(9000)}';

  String get _myName => AuthService.isLoggedIn
      ? (AuthService.user?['name'] ?? 'Anonymous').toString()
      : _guestName;

  String? get _myId => AuthService.userId;

  String _selectedLanguage = 'Java';
  bool _showLineNumbers = true;
  bool _wordWrap = false;
  bool _prefsInit = false;
  int _fontSize = 14;
  bool _isLoading = true;
  bool _isConnected = false;
  String _output = '';
  bool _isRunning = false;
  String _fileName = 'Main.java';
  bool _bottomPanelVisible = false;
  late CodeController _codeController;
  DateTime? _lastEmit;

  // Lock
  PadLock _lock = PadLock.none;
  Timer? _lockTimer;

  bool get _blocked => _lock.blocks(_myId);
  bool get _isReadOnly => _blocked;
  UserRole get _role => _blocked ? UserRole.viewer : UserRole.owner;

  // Cursor tracking
  final ValueNotifier<(int, int)> _cursorPos = ValueNotifier((1, 1));
  final Map<String, RemoteCursor> _cursorMap = {};
  final ValueNotifier<List<RemoteCursor>> _cursors = ValueNotifier([]);
  Timer? _cursorTimer;
  (int, int)? _pendingCursor;

  List<Collaborator> _collaborators = [
    Collaborator(id: '1', name: 'You', color: const Color(0xFFD0D8FF)),
  ];

  @override
  void initState() {
    super.initState();
    _codeController = _makeController('', _selectedLanguage);
    _initPad();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_prefsInit) {
      _prefsInit = true;
      // Phone pe line numbers default off (space bachane ke liye)
      _showLineNumbers = !Ui.isMobile(context);
    }
  }

  // ── Controller helpers ──
  CodeController _makeController(String text, String lang) {
    final c = CodeController(
      text: text,
      language: switch (lang) {
        'Java' => java,
        'Python' => python,
        'JavaScript' => javascript,
        'C++' => cpp,
        _ => dart,
      },
    );
    c.addListener(_onSelectionChanged);
    return c;
  }

  void _replaceController(String text, String lang) {
    _codeController.removeListener(_onSelectionChanged);
    _codeController = _makeController(text, lang);
  }

  /// Server se aaya text lagao, cursor ko safe range mein rakho.
  void _setRemoteText(String content) {
    if (content == _codeController.text) return;
    final oldOffset = _codeController.selection.baseOffset;
    _codeController.text = content;
    _codeController.selection = TextSelection.collapsed(
      offset: oldOffset.clamp(0, content.length).toInt(),
    );
  }

  void _onSelectionChanged() {
    final sel = _codeController.selection;
    if (!sel.isValid) return;

    final text = _codeController.text;
    final offset = sel.baseOffset.clamp(0, text.length).toInt();

    var line = 0;
    for (var i = 0; i < offset; i++) {
      if (text.codeUnitAt(i) == 10) line++;
    }
    final lineStart = offset == 0 ? 0 : text.lastIndexOf('\n', offset - 1) + 1;
    final col = offset - lineStart;

    _cursorPos.value = (line + 1, col + 1);
    _pendingCursor = (line, col);

    // Throttle: max ~14 updates/sec
    if (_cursorTimer?.isActive ?? false) return;
    _cursorTimer = Timer(const Duration(milliseconds: 70), () {
      final p = _pendingCursor;
      if (p != null) {
        SocketService.sendCursorMove(widget.padSlug, p.$1, p.$2);
      }
    });
  }

  /// Koi join/leave kare toh apna caret dobara bhejo,
  /// taaki naye user ko turant dikh jaye.
  void _sendCursorNow() {
    final p = _cursorPos.value;
    SocketService.sendCursorMove(widget.padSlug, p.$1 - 1, p.$2 - 1);
  }

  static Color _parseColor(dynamic v) {
    try {
      final hex = v.toString().replaceFirst('#', '').padLeft(6, '0');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return const Color(0xFFD0D8FF);
    }
  }

  void _publishCursors() {
    _cursors.value = List.unmodifiable(_cursorMap.values);
  }

  // ── Lock state ──
  void _applyLock(PadLock next) {
    _lockTimer?.cancel();
    setState(() => _lock = next);

    // Time poora hote hi editor apne aap unlock
    if (next.active) {
      _lockTimer = Timer(
        next.remaining + const Duration(milliseconds: 400),
        () {
          if (mounted) setState(() => _lock = PadLock.none);
        },
      );
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Ui.rMd),
            side: const BorderSide(color: AppColors.border),
          ),
          content: Text(
            message,
            style: const TextStyle(color: AppColors.textPrimary),
          ),
        ),
      );
  }

  Future<void> _onLockTap() async {
    if (!AuthService.isLoggedIn) {
      final ok = await AuthSheet.show(context);
      if (ok != true || !mounted) return;
      final token = AuthService.token;
      if (token != null) SocketService.identify(token);
      setState(() {}); // login ke baad naam / id refresh
    }
    if (!mounted) return;

    final minutes = await LockDurationSheet.show(context);
    if (minutes == null || !mounted) return;
    SocketService.sendLock(widget.padSlug, minutes);
  }

  void _onUnlockTap() => SocketService.sendUnlock(widget.padSlug);

  // ── Init ──
  Future<void> _initPad() async {
    var pad = await PadService.getPad(widget.padSlug);
    pad ??= await PadService.createPad(slug: widget.padSlug);

    if (pad != null && mounted) {
      setState(() {
        _replaceController(
          (pad!['content'] ?? '').toString(),
          _selectedLanguage,
        );
        _isLoading = false;
      });
    } else {
      if (mounted) setState(() => _isLoading = false);
    }

    _connectSocket();
  }

  void _joinPad() {
    SocketService.joinPad(
      widget.padSlug,
      _myName,
      _myColor,
      token: AuthService.token,
    );
  }

  void _connectSocket() {
    SocketService.connect();

    // Pehli connection + har reconnect pe dobara join (identity bhi wapas)
    SocketService.onConnect(_joinPad);
    if (SocketService.isConnected) _joinPad();

    SocketService.onPadInit((data) {
      if (!mounted) return;
      setState(() {
        _replaceController(
          (data['content'] ?? '').toString(),
          _selectedLanguage,
        );
      });
      final lock = data['lock'];
      _applyLock(
        lock is Map
            ? PadLock.fromJson(Map<String, dynamic>.from(lock))
            : PadLock.none,
      );
    });

    SocketService.onCodeUpdate((content) {
      if (mounted) _setRemoteText(content);
    });

    SocketService.onUsersUpdate((users) {
      if (!mounted) return;
      final ids = users.map((u) => u['id'].toString()).toSet();
      _cursorMap.removeWhere((id, _) => !ids.contains(id));
      _publishCursors();

      setState(() {
        _isConnected = true;
        _collaborators = users.map<Collaborator>((u) {
          return Collaborator(
            id: u['id'].toString(),
            name: u['name'].toString(),
            color: _parseColor(u['color']),
          );
        }).toList();
      });

      _sendCursorNow();
    });

    SocketService.onCursorUpdate((d) {
      if (!mounted) return;
      final id = d['userId'].toString();
      _cursorMap[id] = RemoteCursor(
        id: id,
        name: (d['name'] ?? 'Anonymous').toString(),
        color: _parseColor(d['color']),
        line: (d['line'] as num?)?.toInt() ?? 0,
        column: (d['column'] as num?)?.toInt() ?? 0,
      );
      _publishCursors();
    });

    SocketService.onLanguageUpdate((lang) {
      if (mounted) _changeLanguage(lang, emit: false);
    });

    // Lock lagा / hata / badla
    SocketService.onLockState((d) {
      if (mounted) _applyLock(PadLock.fromJson(d));
    });

    SocketService.onLockError((code, message) => _toast(message));

    // Lock ke wajah se hamara edit reject: server ka text wapas lagao
    SocketService.onEditDenied((d) {
      if (!mounted) return;
      final raw = d['lock'];
      final lock = raw is Map
          ? PadLock.fromJson(Map<String, dynamic>.from(raw))
          : PadLock.none;
      _applyLock(lock);
      _setRemoteText((d['content'] ?? '').toString());
      _toast(
        'Pad is locked by ${lock.byName}. Your last change was not saved.',
      );
    });
  }

  // ── Actions ──
  void _onCodeChanged(String content) {
    final now = DateTime.now();
    _lastEmit = now;
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_lastEmit == now) {
        SocketService.sendCodeChange(widget.padSlug, content);
      }
    });
  }

  void _changeLanguage(String lang, {bool emit = true}) {
    if (emit && _blocked) {
      _toast('Locked by ${_lock.byName}. Language is view only.');
      return;
    }
    setState(() {
      _selectedLanguage = lang;
      _replaceController(_codeController.text, lang);
    });
    if (emit) SocketService.sendLanguageChange(widget.padSlug, lang);
  }

  Future<void> _runCode() async {
    if (_isRunning) return;

    final mobile = Ui.isMobile(context);
    // Phone pe keyboard band karo taaki output panel dikh sake
    if (mobile) FocusManager.instance.primaryFocus?.unfocus();

    setState(() {
      _isRunning = true;
      _output = '';
      if (mobile) _bottomPanelVisible = true;
    });

    final result = await ExecutionService.execute(
      language: _selectedLanguage,
      code: _codeController.text,
    );
    if (mounted) {
      setState(() {
        _isRunning = false;
        _output = result.output;
      });
    }
  }

  void _openNewPad() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => EditorScreen(padSlug: SlugGenerator.generate()),
      ),
    );
  }

  void _showShareDrawer() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ShareDrawer(padSlug: widget.padSlug),
    );
  }

  void _showSettingsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => SettingsSheet(
        currentRole: _role,
        padSlug: widget.padSlug,
        initialAnyoneCanEdit: !_isReadOnly,
        initialLineNumbers: _showLineNumbers,
        initialWordWrap: _wordWrap,
        initialFontSize: _fontSize,
        onReadOnlyChanged: (_) {},
        onLineNumbersChanged: (val) => setState(() => _showLineNumbers = val),
        onWordWrapChanged: (val) => setState(() => _wordWrap = val),
        onFontSizeChanged: (val) => setState(() => _fontSize = val),
        onPadDeleted: () {
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      ),
    );
  }

  @override
  void dispose() {
    _lockTimer?.cancel();
    _cursorTimer?.cancel();
    SocketService.offAll();
    _codeController.removeListener(_onSelectionChanged);
    _codeController.dispose();
    _cursorPos.dispose();
    _cursors.dispose();
    super.dispose();
  }

  // ── Shared pieces ──
  Widget _lockControl() => LockControl(
    lock: _lock,
    loggedIn: AuthService.isLoggedIn,
    myId: _myId,
    onLock: _onLockTap,
    onUnlock: _onUnlockTap,
  );

  Widget _lockBanner() => LockBanner(
    lock: _lock,
    mine: _lock.isMine(_myId),
    onUnlock: _onUnlockTap,
  );

  // ── Build ──
  @override
  Widget build(BuildContext context) {
    final isMobile = Ui.isMobile(context);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: _buildAppBar(isMobile),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOut,
        child: _isLoading
            ? const Center(
                key: ValueKey('loading'),
                child: CircularProgressIndicator(
                  color: Color(0xFF00FF94),
                  strokeWidth: 2,
                ),
              )
            : KeyedSubtree(
                key: const ValueKey('content'),
                child: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
              ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isMobile) {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.border),
      ),
      title: Row(
        children: [
          if (!isMobile) ...[
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.link_rounded,
                color: AppColors.white,
                size: 14,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: PadTitle(padSlug: widget.padSlug, onTitleChanged: (_) {}),
          ),
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: _isConnected ? const Color(0xFF00FF94) : Colors.orange,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color:
                      (_isConnected ? const Color(0xFF00FF94) : Colors.orange)
                          .withValues(alpha: 0.5),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      actions: [
        if (!isMobile) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: AvatarGroup(collaborators: _collaborators, size: 28),
          ),
          const SizedBox(width: 6),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: PermissionBadge(role: _role),
          ),
          const SizedBox(width: 2),
          IconButton(
            onPressed: _showShareDrawer,
            icon: const Icon(
              Icons.share_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ),
          IconButton(
            onPressed: _showSettingsSheet,
            icon: const Icon(
              Icons.tune_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
        ],
        if (isMobile) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: PermissionBadge(role: _role),
          ),
          PopupMenuButton(
            icon: const Icon(
              Icons.more_vert_rounded,
              color: AppColors.textSecondary,
              size: 20,
            ),
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Ui.rMd),
              side: const BorderSide(color: AppColors.border),
            ),
            itemBuilder: (_) => [
              _menuItem(Icons.share_rounded, 'Share', _showShareDrawer),
              _menuItem(Icons.tune_rounded, 'Settings', _showSettingsSheet),
              if (!_blocked)
                _lock.isMine(_myId)
                    ? _menuItem(
                        Icons.lock_open_rounded,
                        'Unlock pad',
                        _onUnlockTap,
                      )
                    : _menuItem(
                        Icons.lock_outline_rounded,
                        'Lock pad',
                        _onLockTap,
                      ),
              _menuItem(Icons.add_rounded, 'New Pad', _openNewPad),
            ],
          ),
        ],
      ],
    );
  }

  PopupMenuItem _menuItem(IconData icon, String label, VoidCallback onTap) {
    return PopupMenuItem(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: Ui.fsMd,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBar({required bool compact}) {
    return EditorStatusBar(
      cursor: _cursorPos,
      isConnected: _isConnected,
      online: _collaborators.length,
      language: _selectedLanguage,
      isReadOnly: _isReadOnly,
      compact: compact,
    );
  }

  Widget _runButton({required bool compact}) {
    return AppButton(
      label: _isRunning ? 'Running' : 'Run',
      icon: Icons.play_arrow_rounded,
      loading: _isRunning,
      compact: compact,
      glow: true,
      onTap: _runCode,
    );
  }

  // ── Editor + (dock ya floating Run) ──
  Widget _buildEditor({required bool dock}) {
    return Stack(
      children: [
        Positioned.fill(
          child: CodeEditorWidget(
            controller: _codeController,
            readOnly: _isReadOnly,
            onChanged: _onCodeChanged,
            fontSize: _fontSize,
            showLineNumbers: _showLineNumbers,
            wordWrap: _wordWrap,
            remoteCursors: _cursors,
          ),
        ),
        if (dock)
          // Tablet/desktop: language + file + Run ek hi dock mein
          Positioned(
            left: 12,
            right: 12,
            bottom: 14,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: LanguageBar(
                  selected: _selectedLanguage,
                  onChanged: _changeLanguage,
                  onFileNameChanged: (n) => setState(() => _fileName = n),
                  trailing: _runButton(compact: true),
                ),
              ),
            ),
          )
        else
          // Phone: floating Run button
          Positioned(
            right: 16,
            bottom: 16,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Ui.rMd),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: _runButton(compact: false),
            ),
          ),
      ],
    );
  }

  // ── Tablet / Desktop ──
  Widget _buildDesktopLayout() {
    return Column(
      children: [
        if (_lock.active) _lockBanner(),
        Expanded(
          child: Row(
            children: [
              Expanded(child: _buildEditor(dock: true)),
              CollabPanel(
                collaborators: _collaborators,
                output: _output,
                isRunning: _isRunning,
                lockControl: _lockControl(),
                onNewPad: _openNewPad,
              ),
            ],
          ),
        ),
        _statusBar(compact: false),
      ],
    );
  }

  // ── Phone ──
  Widget _buildMobileLayout() {
    return LayoutBuilder(
      builder: (context, box) {
        final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
        // Chhoti screen (landscape) pe panel adha-se zyada na le
        final panelH = min(260.0, box.maxHeight * 0.45);
        final showPanel = _bottomPanelVisible && !keyboardOpen;

        return Column(
          children: [
            if (_lock.active) _lockBanner(),
            Expanded(child: _buildEditor(dock: false)),

            // Keyboard khula ho toh toggle bar, panel aur language bar hide
            if (!keyboardOpen)
              PanelToggleBar(
                open: _bottomPanelVisible,
                isRunning: _isRunning,
                online: _collaborators.length,
                onTap: () =>
                    setState(() => _bottomPanelVisible = !_bottomPanelVisible),
              ),

            ClipRect(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeInOut,
                height: showPanel ? panelH : 0,
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: 0,
                  maxHeight: panelH,
                  child: SizedBox(
                    height: panelH,
                    child: MobilePanel(
                      collaborators: _collaborators,
                      output: _output,
                      isRunning: _isRunning,
                      lockControl: _lockControl(),
                      onNewPad: _openNewPad,
                    ),
                  ),
                ),
              ),
            ),

            _statusBar(compact: true),

            if (!keyboardOpen)
              LanguageBar(
                stacked: true,
                selected: _selectedLanguage,
                onChanged: _changeLanguage,
                onFileNameChanged: (n) => setState(() => _fileName = n),
              ),
          ],
        );
      },
    );
  }
}
