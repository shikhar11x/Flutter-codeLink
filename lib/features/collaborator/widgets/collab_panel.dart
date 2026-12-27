import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/ui.dart';
import '../../../core/widgets/app_button.dart';
import '../models/collaborator_model.dart';

class CollabPanel extends StatefulWidget {
  final List<Collaborator> collaborators;
  final String output;
  final bool isRunning;
  final bool isOwner;
  final bool isReadOnly;
  final bool isLocked;
  final String lockedBy;
  final VoidCallback? onLockToggle;
  final VoidCallback? onNewPad;

  const CollabPanel({
    super.key,
    required this.collaborators,
    this.output = '',
    this.isRunning = false,
    this.isOwner = false,
    this.isReadOnly = false,
    this.isLocked = false,
    this.lockedBy = '',
    this.onLockToggle,
    this.onNewPad,
  });

  @override
  State<CollabPanel> createState() => _CollabPanelState();
}

class _CollabPanelState extends State<CollabPanel> {
  double _width = 240;
  static const double _minW = 200;
  static const double _maxW = 440;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Drag handle
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragUpdate: (d) => setState(() {
            _width = (_width - d.delta.dx).clamp(_minW, _maxW).toDouble();
          }),
          child: const MouseRegion(
            cursor: SystemMouseCursors.resizeColumn,
            child: SizedBox(
              width: 8,
              child: Center(
                child: SizedBox(
                  width: 1,
                  height: double.infinity,
                  child: ColoredBox(color: AppColors.border),
                ),
              ),
            ),
          ),
        ),

        SizedBox(
          width: _width,
          child: DecoratedBox(
            decoration: const BoxDecoration(color: AppColors.surface),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PanelHeader(
                  label: 'Collaborators',
                  count: widget.collaborators.length,
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    children: [
                      for (final c in widget.collaborators)
                        CollaboratorTile(collaborator: c),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                  child: LockControl(
                    isOwner: widget.isOwner,
                    isReadOnly: widget.isReadOnly,
                    isLocked: widget.isLocked,
                    lockedBy: widget.lockedBy,
                    onToggle: widget.onLockToggle,
                  ),
                ),
                const SizedBox(height: 6),
                Container(height: 1, color: AppColors.border),
                _PanelHeader(
                  label: widget.isRunning ? 'Running…' : 'Output',
                  active: widget.isRunning,
                ),
                Expanded(
                  child: OutputView(
                    output: widget.output,
                    isRunning: widget.isRunning,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: AppButton(
                    label: 'New Pad',
                    icon: Icons.add_rounded,
                    expand: true,
                    onTap: widget.onNewPad,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PanelHeader extends StatelessWidget {
  final String label;
  final int? count;
  final bool active;

  const _PanelHeader({required this.label, this.count, this.active = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      child: Row(
        children: [
          if (active) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: AppColors.green,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.green.withValues(alpha: 0.6),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: Ui.fsXs,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
            ),
          ),
          const Spacer(),
          if (count != null)
            Text(
              '$count',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: Ui.fsXs,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

/// Desktop panel aur mobile panel dono yahi use karte hain.
class CollaboratorTile extends StatelessWidget {
  final Collaborator collaborator;

  const CollaboratorTile({super.key, required this.collaborator});

  @override
  Widget build(BuildContext context) {
    final c = collaborator;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.color, shape: BoxShape.circle),
            child: Text(
              c.initials,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              c.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: Ui.fsMd,
              ),
            ),
          ),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: c.color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: c.color.withValues(alpha: 0.6),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LockControl extends StatelessWidget {
  final bool isOwner;
  final bool isReadOnly;
  final bool isLocked;
  final String lockedBy;
  final VoidCallback? onToggle;

  const LockControl({
    super.key,
    required this.isOwner,
    required this.isReadOnly,
    required this.isLocked,
    required this.lockedBy,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    if (isOwner) {
      return AppButton(
        label: isReadOnly ? 'Unlock pad' : 'Lock pad',
        icon: isReadOnly ? Icons.lock_rounded : Icons.lock_open_rounded,
        style: AppButtonStyle.secondary,
        compact: true,
        expand: true,
        onTap: onToggle,
      );
    }
    if (isLocked) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(Ui.rMd),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            const Icon(Icons.lock_rounded, size: 13, color: Colors.orange),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Locked by $lockedBy',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.orange, fontSize: Ui.fsSm),
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class OutputView extends StatelessWidget {
  final String output;
  final bool isRunning;

  const OutputView({super.key, required this.output, required this.isRunning});

  @override
  Widget build(BuildContext context) {
    final empty = output.isEmpty;
    final text = empty
        ? (isRunning ? 'Running…' : 'Run your code to see the output here.')
        : output;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
      child: SelectableText(
        text,
        style: GoogleFonts.jetBrainsMono(
          fontSize: 12,
          height: 1.6,
          color: empty ? AppColors.textMuted : AppColors.textPrimary,
        ),
      ),
    );
  }
}