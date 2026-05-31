import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_typography.dart';

enum WCButtonVariant { primary, secondary, outline, ghost, danger }

class WCButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final WCButtonVariant variant;
  final bool isLoading;
  final bool fullWidth;
  final IconData? icon;
  final double? height;
  final EdgeInsetsGeometry? padding;

  const WCButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = WCButtonVariant.primary,
    this.isLoading = false,
    this.fullWidth = true,
    this.icon,
    this.height,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final bg = _bgColor;
    final fg = _fgColor;
    final border = _borderSide;

    Widget child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 8),
              ],
              Text(label, style: AppTypography.buttonMd.copyWith(color: fg)),
            ],
          );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: fullWidth ? double.infinity : null,
      height: height ?? AppSizes.buttonHeight,
      child: TextButton(
        onPressed: isLoading ? null : onPressed,
        style: TextButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          padding: padding ??
              const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            side: border,
          ),
          minimumSize: fullWidth ? const Size(double.infinity, 52) : null,
        ),
        child: child,
      ),
    );
  }

  Color get _bgColor {
    switch (variant) {
      case WCButtonVariant.primary:   return AppColors.primary;
      case WCButtonVariant.secondary: return AppColors.accentLight;
      case WCButtonVariant.outline:   return Colors.transparent;
      case WCButtonVariant.ghost:     return Colors.transparent;
      case WCButtonVariant.danger:    return AppColors.error;
    }
  }

  Color get _fgColor {
    switch (variant) {
      case WCButtonVariant.primary:   return Colors.white;
      case WCButtonVariant.secondary: return AppColors.primary;
      case WCButtonVariant.outline:   return AppColors.primary;
      case WCButtonVariant.ghost:     return AppColors.textSecondary;
      case WCButtonVariant.danger:    return Colors.white;
    }
  }

  BorderSide get _borderSide {
    if (variant == WCButtonVariant.outline) {
      return const BorderSide(color: AppColors.primary, width: 1.5);
    }
    return BorderSide.none;
  }
}

/// Small icon button with optional badge
class WCIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;
  final Color? bgColor;
  final double size;
  final int? badge;
  final double padding;

  const WCIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.color,
    this.bgColor,
    this.size = 22,
    this.badge,
    this.padding = 10,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsets.all(padding),
            decoration: bgColor != null
                ? BoxDecoration(color: bgColor, shape: BoxShape.circle)
                : null,
            child: Icon(icon, size: size, color: color ?? AppColors.textPrimary),
          ),
          if (badge != null && badge! > 0)
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                width: 16,
                height: 16,
                decoration: const BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    badge! > 9 ? '9+' : '$badge',
                    style: AppTypography.bodyXs
                        .copyWith(color: Colors.white, fontSize: 9),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
