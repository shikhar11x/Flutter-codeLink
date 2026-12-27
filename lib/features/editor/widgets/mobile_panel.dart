import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/ui.dart';
import '../../../core/widgets/app_button.dart';
import '../../collaborator/models/collaborator_model.dart';
import '../../collaborator/widgets/collab_panel.dart';

class MobilePanel extends StatefulWidget {
  final List<Collaborator> collaborators;
  final String output;
  final bool isRunning;
  final bool isOwner;
  final bool isReadOnly;
  final bool isLocked;
  final String lockedBy;
  final VoidCallback? onLockToggle;
  final VoidCallback? onNewPad;

  const MobilePanel({
    super.key,
    required this.collaborators,
    required this.output,
    required this.isRunning,
    required this.isOwner,
    required this.isReadOnly,
    required this.isLocked,
    required this.lockedBy,
    this.onLockToggle,
    this.onNewPad,
  });

  @override
  State<MobilePanel> createState() => _MobilePanelState();
}

class _MobilePanelState extends State<MobilePanel> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 44,
            child: Row(
              children: [
                const SizedBox(width: 4),
                _Tab(
                  label: 'Output',
                  selected: _tab == 0,
                  pulse: widget.isRunning,
                  onTap: () => setState(() => _tab = 0),
                ),
                _Tab(
                  label: 'Collaborators',
                  count: widget.collaborators.length,
                  selected: _tab == 1,
                  onTap: () => setState(() => _tab = 1),
                ),
                const Spacer(),
                AppButton(
                  label: 'New Pad',
                  icon: Icons.add_rounded,
                  compact: true,
                  onTap: widget.onNewPad,
                ),
                const SizedBox(width: 10),
              ],
            ),
          ),
          Container(height: 1, color: AppColors.border),
          Expanded(
            child: _tab == 0
                ? OutputView(
                    output: widget.output,
                    isRunning: widget.isRunning,
                  )
                : ListView(
                    padding: const EdgeInsets.all(14),
                    children: [
                      for (final c in widget.collaborators)
                        CollaboratorTile(collaborator: c),
                      const SizedBox(height: 8),
                      LockControl(
                        isOwner: widget.isOwner,
                        isReadOnly: widget.isReadOnly,
                        isLocked: widget.isLocked,
                        lockedBy: widget.lockedBy,
                        onToggle: widget.onLockToggle,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final bool selected;
  final bool pulse;
  final int? count;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
    this.pulse = false,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.white : Colors.transparent,
              width: 1.5,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (pulse)
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(right: 6),
                decoration: const BoxDecoration(
                  color: AppColors.green,
                  shape: BoxShape.circle,
                ),
              ),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontSize: Ui.fsMd,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Text(
                '$count',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: Ui.fsSm,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}