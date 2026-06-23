import 'package:flutter/material.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/theme/values.dart';

class AppTextInputTheme {
  static InputDecoration decoration(BuildContext context) {
    final theme = AppTextInputTheme.theme(context);
    
    return InputDecoration(
      filled: theme.filled,
      fillColor: theme.fillColor,
      border: theme.border,
      enabledBorder: theme.enabledBorder,
      focusedBorder: theme.focusedBorder,
      errorBorder: theme.errorBorder,
      focusedErrorBorder: theme.focusedErrorBorder,
      errorStyle: theme.errorStyle,
      floatingLabelStyle: theme.floatingLabelStyle,
    );
  }

  static InputDecorationTheme theme(BuildContext context) {
    final colors = context.myColors;
    
    final baseBorder = OutlineInputBorder(
      borderRadius: AppVal.roundedLg,
      borderSide: BorderSide(color: colors.borderMain, width: 2),
    );

    return InputDecorationTheme(
      filled: true,
      fillColor: colors.bgMain,

      floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
        if (states.contains(WidgetState.error)) return TextStyle(color: colors.error);
        if (states.contains(WidgetState.focused)) return TextStyle(color: colors.primary);
        return TextStyle(color: colors.textMuted);
      }),

      border: baseBorder,
      enabledBorder: baseBorder,
      
      focusedBorder: baseBorder.copyWith(
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),

      errorBorder: baseBorder.copyWith(
        borderSide: BorderSide(color: colors.error, width: 2),
      ),
      focusedErrorBorder: baseBorder.copyWith(
        borderSide: BorderSide(color: colors.error, width: 2),
      ),

      errorStyle: TextStyle(
        color: colors.error,
        fontSize: 13.0,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}