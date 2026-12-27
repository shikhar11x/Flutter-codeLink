import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/ui.dart';

class LanguageBar extends StatefulWidget {
  final String selected;
  final Function(String) onChanged;
  final Function(String)? onFileNameChanged;

  /// true  -> phone: full-width, do rows, neeche attached.
  /// false -> tablet/desktop: floating dock (trailing mein Run button).
  final bool stacked;
  final Widget? trailing;

  static const languages = ['Java', 'Python', 'JavaScript', 'C++', 'Dart'];

  const LanguageBar({
    super.key,
    required this.selected,
    required this.onChanged,
    this.onFileNameChanged,
    this.stacked = false,
    this.trailing,
  });

  @override
  State<LanguageBar> createState() => _LanguageBarState();
}

class _LanguageBarState extends State<LanguageBar> {
  static const _defaultFiles = {
    'Java': 'Main.java',
    'Python': 'main.py',
    'JavaScript': 'index.js',
    'C++': 'main.cpp',
    'Dart': 'main.dart',
  };

  bool _editing = false;
  late String _fileName;
  late final TextEditingController _fileController;

  @override
  void initState() {
    super.initState();
    _fileName = _defaultFiles[widget.selected] ?? 'main';
    _fileController = TextEditingController(text: _fileName);
  }

  @override
  void didUpdateWidget(LanguageBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) {
      _fileName = _defaultFiles[widget.selected] ?? 'main';
      _fileController.text = _fileName;
    }
  }

  @override
  void dispose() {
    _fileController.dispose();
    super.dispose();
  }

  void _stopEdit() {
    if (!_editing) return;
    final name = _fileController.text.trim();
    setState(() {
      _editing = false;
      _fileName =
          name.isEmpty ? (_defaultFiles[widget.selected] ?? 'main') : name;
      _fileController.text = _fileName;
    });
    widget.onFileNameChanged?.call(_fileName);
  }

  TextStyle _mono(Color c) =>
      GoogleFonts.jetBrainsMono(color: c, fontSize: 11.5);

  @override
  Widget build(BuildContext context) {
    if (widget.stacked) return _buildStacked();
    return LayoutBuilder(builder: (_, c) => _buildDock(c.maxWidth));
  }

  // ── Phone: full-width, do rows ──
  Widget _buildStacked() {
    return Container(
      width: double.infinity,
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fileChip(),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: _chips()),
          ),
        ],
      ),
    );
  }

  // ── Tablet / desktop: floating dock ──
  Widget _buildDock(double maxW) {
    final wide = maxW >= 640;

    final decoration = BoxDecoration(
      color: AppColors.surface.withValues(alpha: 0.97),
      borderRadius: BorderRadius.circular(Ui.rMd + 4),
      border: Border.all(color: AppColors.border),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.45),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
    );

    // Jagah kaafi ho toh ek row
    if (wide) {
      return Container(
        padding: const EdgeInsets.all(6),
        decoration: decoration,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _fileChip(),
            const SizedBox(width: 8),
            _divider(),
            const SizedBox(width: 6),
            ..._chips(),
            if (widget.trailing != null) ...[
              const SizedBox(width: 4),
              _divider(),
              const SizedBox(width: 8),
              widget.trailing!,
            ],
          ],
        ),
      );
    }

    // Jagah kam (tablet) toh do rows, overlap nahi hoga
    return SizedBox(
      width: maxW,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: decoration,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _fileChip(),
                const Spacer(),
                if (widget.trailing != null) widget.trailing!,
              ],
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: _chips()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 18, color: AppColors.border);

  Widget _fileChip() {
    return GestureDetector(
      onTap: () => setState(() => _editing = true),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: Ui.hSm,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: _editing
              ? AppColors.green.withValues(alpha: 0.1)
              : AppColors.card,
          borderRadius: BorderRadius.circular(Ui.rSm + 2),
          border: Border.all(
            color: _editing
                ? AppColors.green.withValues(alpha: 0.4)
                : AppColors.border,
          ),
        ),
        child: _editing
            ? SizedBox(
                width: 110,
                child: TextField(
                  controller: _fileController,
                  autofocus: true,
                  onSubmitted: (_) => _stopEdit(),
                  onTapOutside: (_) => _stopEdit(),
                  style: _mono(AppColors.green),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.insert_drive_file_rounded,
                    size: 12,
                    color: AppColors.green.withValues(alpha: 0.8),
                  ),
                  const SizedBox(width: 6),
                  Text(_fileName, style: _mono(AppColors.green)),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.edit_rounded,
                    size: 10,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
      ),
    );
  }

  List<Widget> _chips() {
    return LanguageBar.languages.map((lang) {
      final isSelected = widget.selected == lang;
      return Padding(
        padding: const EdgeInsets.only(right: 2),
        child: GestureDetector(
          onTap: () => widget.onChanged(lang),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: Ui.hSm,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.white.withValues(alpha: 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(Ui.rSm + 2),
              border: Border.all(
                color: isSelected
                    ? AppColors.white.withValues(alpha: 0.2)
                    : Colors.transparent,
              ),
            ),
            child: Text(
              lang,
              style: TextStyle(
                color: isSelected
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontSize: Ui.fsSm,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        ),
      );
    }).toList();
  }
}