import 'package:flutter/material.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/theme/values.dart';

class AppSnackBar {
  static SnackBar _baseSnackBar({
    required BuildContext context,
    required String message,
    required Color backgroundColor,
    IconData? icon,
  }) {
    return SnackBar(
      content: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: backgroundColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppVal.roundedMd),
      margin: const EdgeInsets.all(20),
      duration: const Duration(seconds: 3),
    );
  }

  static void showError(BuildContext context, String message) {
    final colors = context.myColors;
    ScaffoldMessenger.of(context).showSnackBar(
      _baseSnackBar(
        context: context,
        message: message,
        backgroundColor: colors.error,
        icon: Icons.error_outline_rounded,
      ),
    );
  }

  static void showInfo(BuildContext context, String message) {
    final colors = context.myColors;
    ScaffoldMessenger.of(context).showSnackBar(
      _baseSnackBar(
        context: context,
        message: message,
        backgroundColor: colors.bgSub,
        icon: Icons.info_outline_rounded,
      ),
    );
  }

  static void showSuccess(BuildContext context, String message) {
    final colors = context.myColors;
    ScaffoldMessenger.of(context).showSnackBar(
      _baseSnackBar(
        context: context,
        message: message,
        backgroundColor: colors.bgSub,
        icon: Icons.check_circle_outline_rounded,
      ),
    );
  }
}