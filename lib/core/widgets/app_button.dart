import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../theme/ui.dart';

enum AppButtonStyle { primary, secondary }

class AppButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool loading;
  final bool compact;
  final bool expand;
  final bool glow;
  final AppButtonStyle style;

  const AppButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.loading = false,
    this.compact = false,
    this.expand = false,
    this.glow = false,
    this.style = AppButtonStyle.primary,
  });

  @override
  Widget build(BuildContext context) {
    final isPrimary = style == AppButtonStyle.primary && !loading;
    final fg = isPrimary
        ? Colors.black
        : (loading ? AppColors.textSecondary : AppColors.textPrimary);
    final radius = BorderRadius.circular(Ui.rMd);
    final enabled = onTap != null && !loading;

    final button = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: compact ? Ui.hSm : Ui.hMd,
      decoration: BoxDecoration(
        color: isPrimary ? AppColors.whiteDim : AppColors.card,
        borderRadius: radius,
        border: Border.all(
          color: isPrimary ? Colors.transparent : AppColors.border,
        ),
        boxShadow: (isPrimary && glow)
            ? [
                BoxShadow(
                  color: AppColors.white.withValues(alpha: 0.14),
                  blurRadius: 18,
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (loading)
                  const SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.textSecondary,
                    ),
                  )
                else if (icon != null)
                  Icon(icon, size: compact ? 15 : 17, color: fg),
                if (loading || icon != null) const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: fg,
                    fontSize: compact ? Ui.fsSm : Ui.fsMd,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final result = Opacity(
      opacity: (onTap == null && !loading) ? 0.5 : 1,
      child: button,
    );
    return expand ? SizedBox(width: double.infinity, child: result) : result;
  }
}