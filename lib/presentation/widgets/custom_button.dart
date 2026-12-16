import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';

enum ButtonVariant { primary, secondary, brown, outlined, text }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final ButtonVariant variant;
  final IconData? icon;
  final double? width;
  final double height;
  final double borderRadius;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.variant = ButtonVariant.primary,
    this.icon,
    this.width,
    this.height = AppDimensions.buttonHeight,
    this.borderRadius = AppDimensions.radiusMd,
  });

  @override
  Widget build(BuildContext context) {
    if (variant == ButtonVariant.text) {
      return TextButton(
        onPressed: isLoading ? null : onPressed,
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.brown,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      );
    }

    final isOutlined = variant == ButtonVariant.outlined;

    Color getBgColor() {
      switch (variant) {
        case ButtonVariant.primary:
          return AppColors.primary;
        case ButtonVariant.secondary:
          return AppColors.secondary;
        case ButtonVariant.brown:
          return AppColors.brown;
        case ButtonVariant.outlined:
          return Colors.transparent;
        case ButtonVariant.text:
          return Colors.transparent;
      }
    }

    Color getTextColor() {
      switch (variant) {
        case ButtonVariant.primary:
          return AppColors.white;
        case ButtonVariant.secondary:
          return AppColors.darkText;
        case ButtonVariant.brown:
          return AppColors.white;
        case ButtonVariant.outlined:
          return AppColors.darkText;
        case ButtonVariant.text:
          return AppColors.brown;
      }
    }

    final child = isLoading
        ? SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(getTextColor()),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: getTextColor()),
                const SizedBox(width: 8),
              ],
              Text(
                text,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: getTextColor(),
                  letterSpacing: 0.3,
                ),
              ),
            ],
          );

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: getBgColor(),
          foregroundColor: getTextColor(),
          elevation: isOutlined ? 0 : 1,
          shadowColor: AppColors.shadow,
          side: isOutlined ? const BorderSide(color: AppColors.border, width: 1.4) : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        onPressed: isLoading ? null : onPressed,
        child: child,
      ),
    );
  }
}
