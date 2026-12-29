import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';

class RemoteCursor {
  final String id;
  final String name;
  final Color color;
  final int line; // 0-based
  final int column; // 0-based

  const RemoteCursor({
    required this.id,
    required this.name,
    required this.color,
    required this.line,
    required this.column,
  });
}

class EditorMetrics {
  EditorMetrics._();
  static const double lineHeightFactor = 1.6;
}

/// Caret ki jagah editor ke asli text layout se naapta hai,
/// isliye phone / tablet / web sab pe sahi baithta hai.
class RemoteCursorsLayer extends StatefulWidget {
  final ValueListenable<List<RemoteCursor>> cursors;
  final CodeController controller;
  final GlobalKey fieldKey;
  final double fontSize;
  final bool hasGutter;
  final bool wrap;

  const RemoteCursorsLayer({
    super.key,
    required this.cursors,
    required this.controller,
    required this.fieldKey,
    required this.fontSize,
    required this.hasGutter,
    required this.wrap,
  });

  @override
  State<RemoteCursorsLayer> createState() => _RemoteCursorsLayerState();
}

class _RemoteCursorsLayerState extends State<RemoteCursorsLayer> {
  Map<String, Rect> _rects = {};
  bool _pending = false;

  @override
  void initState() {
    super.initState();
    widget.cursors.addListener(_schedule);
    widget.controller.addListener(_schedule);
    _schedule();
  }

  @override
  void didUpdateWidget(RemoteCursorsLayer old) {
    super.didUpdateWidget(old);
    if (old.cursors != widget.cursors) {
      old.cursors.removeListener(_schedule);
      widget.cursors.addListener(_schedule);
    }
    if (old.controller != widget.controller) {
      old.controller.removeListener(_schedule);
      widget.controller.addListener(_schedule);
    }
    // font size / gutter / wrap badle toh positions dobara naapo
    _schedule();
  }

  @override
  void dispose() {
    widget.cursors.removeListener(_schedule);
    widget.controller.removeListener(_schedule);
    super.dispose();
  }

  void _schedule() {
    if (_pending) return;
    _pending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pending = false;
      if (mounted) _recompute();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  RenderEditable? _findEditable() {
    final root = widget.fieldKey.currentContext;
    if (root == null) return null;

    final found = <RenderEditable>[];
    void visit(Element e) {
      final ro = e.renderObject;
      if (e is RenderObjectElement && ro is RenderEditable) {
        found.add(ro);
        return;
      }
      e.visitChildren(visit);
    }

    root.visitChildElements(visit);
    if (found.isEmpty) return null;

    final text = widget.controller.text;
    return found.firstWhere(
      (r) => r.text?.toPlainText() == text,
      orElse: () => found.last,
    );
  }

  List<int> _lineStarts(String t) {
    final s = <int>[0];
    for (var i = 0; i < t.length; i++) {
      if (t.codeUnitAt(i) == 10) s.add(i + 1);
    }
    return s;
  }

  void _recompute() {
    final layerBox = context.findRenderObject();
    final editable = _findEditable();
    if (layerBox is! RenderBox || !layerBox.hasSize) return;
    if (editable == null || !editable.hasSize) return;

    final text = widget.controller.text;
    final starts = _lineStarts(text);
    final next = <String, Rect>{};

    try {
      for (final c in widget.cursors.value) {
        final line = c.line.clamp(0, starts.length - 1).toInt();
        final start = starts[line];
        final end = line + 1 < starts.length ? starts[line + 1] - 1 : text.length;
        final offset = start + c.column.clamp(0, end - start).toInt();

        final r = editable.getLocalRectForCaret(TextPosition(offset: offset));
        final p = layerBox.globalToLocal(editable.localToGlobal(r.topLeft));
        next[c.id] = Rect.fromLTWH(p.dx, p.dy, r.width, r.height);
      }
    } catch (_) {
      return; // layout abhi ready nahi, agle frame mein dobara
    }

    if (!_same(next, _rects)) setState(() => _rects = next);
  }

  bool _same(Map<String, Rect> a, Map<String, Rect> b) {
    if (a.length != b.length) return false;
    for (final e in a.entries) {
      if (b[e.key] != e.value) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.cursors.value;

    return IgnorePointer(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final c in list)
            if (_rects[c.id] != null)
              AnimatedPositioned(
                key: ValueKey(c.id),
                duration: const Duration(milliseconds: 120),
                curve: Curves.easeOutCubic,
                left: _rects[c.id]!.left,
                top: _rects[c.id]!.top,
                child: _Caret(
                  cursor: c,
                  height: _rects[c.id]!.height < 12 ? 12 : _rects[c.id]!.height,
                  // top line pe tag upar jagah nahi paata, isliye neeche
                  tagBelow: _rects[c.id]!.top < 18,
                ),
              ),
        ],
      ),
    );
  }
}

class _Caret extends StatelessWidget {
  final RemoteCursor cursor;
  final double height;
  final bool tagBelow;

  const _Caret({
    required this.cursor,
    required this.height,
    required this.tagBelow,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 2,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: cursor.color,
                borderRadius: BorderRadius.circular(1),
                boxShadow: [
                  BoxShadow(
                    color: cursor.color.withValues(alpha: 0.55),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: tagBelow ? height : null,
            bottom: tagBelow ? null : height,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: cursor.color,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(tagBelow ? 0 : 4),
                    topRight: const Radius.circular(4),
                    bottomLeft: Radius.circular(tagBelow ? 4 : 0),
                    bottomRight: const Radius.circular(4),
                  ),
                ),
                child: Text(
                  cursor.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}