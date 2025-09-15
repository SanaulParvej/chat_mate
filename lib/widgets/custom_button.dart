import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

/// Custom button widget with consistent styling
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double height;
  final double borderRadius;
  final IconData? icon;
  final bool isExpanded;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height = 50,
    this.borderRadius = 12,
    this.icon,
    this.isExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    Widget buttonContent = Row(
      mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null && !isLoading) ...[
          Icon(
            icon,
            color: _getTextColor(isDarkMode),
            size: 20,
          ),
          const SizedBox(width: 8),
        ],
        if (isLoading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                _getTextColor(isDarkMode),
              ),
            ),
          )
        else
          Text(
            text,
            style: TextStyle(
              color: _getTextColor(isDarkMode),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );

    Widget button = isOutlined
        ? OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: backgroundColor ?? AppConstants.primaryColor,
                width: 2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              minimumSize: Size(width ?? 0, height),
            ),
            child: buttonContent,
          )
        : ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: _getBackgroundColor(isDarkMode),
              foregroundColor: _getTextColor(isDarkMode),
              elevation: isLoading ? 0 : 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              minimumSize: Size(width ?? 0, height),
            ),
            child: buttonContent,
          );

    return isExpanded
        ? SizedBox(
            width: width ?? double.infinity,
            child: button,
          )
        : button;
  }

  Color _getBackgroundColor(bool isDarkMode) {
    if (backgroundColor != null) return backgroundColor!;
    if (isOutlined) return Colors.transparent;
    return AppConstants.primaryColor;
  }

  Color _getTextColor(bool isDarkMode) {
    if (textColor != null) return textColor!;
    if (isOutlined) {
      return backgroundColor ?? AppConstants.primaryColor;
    }
    return Colors.white;
  }
}

/// Small custom button for actions
class CustomIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? backgroundColor;
  final double size;
  final String? tooltip;

  const CustomIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.color,
    this.backgroundColor,
    this.size = 48,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: backgroundColor ??
          (isDarkMode ? AppConstants.darkSurfaceColor : Colors.grey[100]),
      borderRadius: BorderRadius.circular(size / 2),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(size / 2),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size / 2),
          ),
          child: Icon(
            icon,
            color: color ??
                (isDarkMode
                    ? AppConstants.textColorDark
                    : AppConstants.textColorPrimary),
            size: size * 0.5,
          ),
        ),
      ),
    );
  }
}
