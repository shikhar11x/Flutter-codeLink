import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';

class EditorStatusBar extends StatelessWidget {
  final ValueListenable<(int, int)> cursor;
  final bool isConnected;
  final int online;
  final String language;
  final bool isReadOnly;
  final bool compact;

  const EditorStatusBar({
    super.key,
    required this.cursor,
    required this.isConnected,
    required this.online,
    required this.language,
    required this.isReadOnly,
    this.compact = false,
  });

  TextStyle get _style => GoogleFonts.jetBrainsMono(
        fontSize: 10.5,
        color: AppColors.textSecondary,
      );

  @override
  Widget build(BuildContext context) {
    final dotColor = isConnected ? AppColors.green : Colors.orange;

    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: dotColor.withValues(alpha: 0.6),
                  blurRadius: 5,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(isConnected ? 'Live' : 'Connecting', style: _style),
          const SizedBox(width: 14),
          ValueListenableBuilder<(int, int)>(
            valueListenable: cursor,
            builder: (_, p, _) =>
                Text('Ln ${p.$1}, Col ${p.$2}', style: _style),
          ),
          const Spacer(),
          if (isReadOnly) ...[
            const Icon(Icons.lock_rounded, size: 11, color: Colors.orange),
            const SizedBox(width: 4),
            Text('Read-only', style: _style.copyWith(color: Colors.orange)),
            const SizedBox(width: 14),
          ],
          if (!compact) ...[
            const Icon(
              Icons.people_outline_rounded,
              size: 12,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Text('$online online', style: _style),
            const SizedBox(width: 14),
          ],
          Text(language, style: _style),
          if (!compact) ...[
            const SizedBox(width: 14),
            Text('UTF-8', style: _style),
          ],
        ],
      ),
    );
  }
}