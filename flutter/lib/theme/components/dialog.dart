import 'package:flutter/material.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/theme/values.dart';

class AppDialogTheme {
  static DialogThemeData theme(BuildContext context) {
    final colors = context.myColors;

    return DialogThemeData(
      backgroundColor: colors.bgMain,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppVal.r_md),
      ),
      titleTextStyle: TextStyle(
        fontSize: 25,
        fontWeight: FontWeight.bold,
        color: colors.primary,
      ),
      contentTextStyle: TextStyle(
        fontSize: 16,
        color: colors.textMain,
      ),
      actionsPadding: const EdgeInsets.symmetric(
        vertical: AppVal.p_md,
      ),
    );
  }
}
