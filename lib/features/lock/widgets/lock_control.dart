import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/ui.dart';
import '../../../core/widgets/app_button.dart';
import '../models/pad_lock.dart';
import 'lock_countdown.dart';

class LockControl extends StatelessWidget {
  final PadLock lock;
  final bool loggedIn;
  final String? myId;
  final VoidCallback onLock;
  final VoidCallback onUnlock;

  const LockControl({
    super.key,
    required this.lock,
    required this.loggedIn,
    required this.myId,
    required this.onLock,
    required this.onUnlock,
  });

  @override
  Widget build(BuildContext context) {
    // Unlocked: Lock button (guest ko login prompt)
    if (!lock.active) {
      return AppButton(
        label: loggedIn ? 'Lock pad' : 'Log in to lock',
        icon: loggedIn ? Icons.lock_outline_rounded : Icons.login_rounded,
        style: AppButtonStyle.secondary,
        compact: true,
        expand: true,
        onTap: onLock,
      );
    }

    final mine = lock.isMine(myId);
    final color = mine ? AppColors.green : Colors.orange;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Ui.rMd),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lock_rounded, size: 14, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  mine ? 'Locked by you' : 'Locked by ${lock.byName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: Ui.fsMd,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LockCountdown(
            lock: lock,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: Ui.fsSm,
            ),
          ),
          const SizedBox(height: 10),
          if (mine)
            AppButton(
              label: 'Unlock',
              icon: Icons.lock_open_rounded,
              style: AppButtonStyle.secondary,
              compact: true,
              expand: true,
              onTap: onUnlock,
            )
          else
            Text(
              'Only ${lock.byName} can unlock this pad.',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: Ui.fsSm,
                height: 1.4,
              ),
            ),
        ],
      ),
    );
  }
}