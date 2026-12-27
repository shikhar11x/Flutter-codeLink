import 'package:flutter/material.dart';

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

/// Cursor position ke liye measurements.
/// Agar cursor thoda idhar-udhar dikhe toh sirf yeh 3 numbers tune karo.
class EditorMetrics {
  EditorMetrics._();

  static const double lineHeightFactor = 1.6;
  static const double charWidthFactor = 0.6; // JetBrains Mono: 0.6em per char

  static const double topInset = 21; // editor ke top se pehli line tak
  static const double leftWithGutter = 70; // line numbers ON
  static const double leftWithoutGutter = 16; // line numbers OFF
}

class RemoteCursorsLayer extends StatelessWidget {
  final List<RemoteCursor> cursors;
  final double fontSize;
  final bool hasGutter;

  const RemoteCursorsLayer({
    super.key,
    required this.cursors,
    required this.fontSize,
    required this.hasGutter,
  });

  @override
  Widget build(BuildContext context) {
    final lineH = fontSize * EditorMetrics.lineHeightFactor;
    final charW = fontSize * EditorMetrics.charWidthFactor;
    final left0 = hasGutter
        ? EditorMetrics.leftWithGutter
        : EditorMetrics.leftWithoutGutter;

    return IgnorePointer(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final c in cursors)
            AnimatedPositioned(
              key: ValueKey(c.id),
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
              left: left0 + c.column * charW,
              top: EditorMetrics.topInset + c.line * lineH,
              child: _Caret(cursor: c, height: lineH),
            ),
        ],
      ),
    );
  }
}

class _Caret extends StatelessWidget {
  final RemoteCursor cursor;
  final double height;

  const _Caret({required this.cursor, required this.height});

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
            bottom: height,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: cursor.color,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(4),
                    bottomRight: Radius.circular(4),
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