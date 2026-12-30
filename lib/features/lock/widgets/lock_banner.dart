import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/ui.dart';
import '../../../core/widgets/app_button.dart';
import '../models/pad_lock.dart';
import 'lock_countdown.dart';

class LockBanner extends StatelessWidget {
  final PadLock lock;
  final bool mine;
  final VoidCallback? onUnlock;

  const LockBanner({
    super.key,
    required this.lock,
    required this.mine,
    this.onUnlock,
  });

  @override
  Widget build(BuildContext context) {
    final color = mine ? AppColors.green : Colors.orange;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        border: Border(
          bottom: BorderSide(color: color.withValues(alpha: 0.25)),
        ),
      ),
      child: Row(
        children: [
          Icon(
            mine ? Icons.lock_rounded : Icons.lock_outline_rounded,
            size: 15,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        mine ? 'You locked this pad' : 'Locked by ${lock.byName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: color,
                          fontSize: Ui.fsMd,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Text(
                      '  ·  ',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    LockCountdown(
                      lock: lock,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: Ui.fsSm,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  mine
                      ? 'Others can view and run code, but not edit.'
                      : 'View only. Only ${lock.byName} can unlock this pad.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: Ui.fsXs,
                  ),
                ),
              ],
            ),
          ),
          if (mine && onUnlock != null) ...[
            const SizedBox(width: 8),
            AppButton(
              label: 'Unlock',
              icon: Icons.lock_open_rounded,
              style: AppButtonStyle.secondary,
              compact: true,
              onTap: onUnlock,
            ),
          ],
        ],
      ),
    );
  }
}