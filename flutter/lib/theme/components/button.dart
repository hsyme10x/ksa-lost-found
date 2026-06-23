import 'package:flutter/material.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/theme/values.dart';

class AppButtonTheme {
  static ButtonStyle primaryBtn(BuildContext context) {
    final colors = context.myColors;
    
    return ElevatedButton.styleFrom(
      backgroundColor: colors.primary,
      foregroundColor: Colors.white,

      disabledBackgroundColor: colors.primary.withValues(alpha: 0.5),
      disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
      
      shape: RoundedRectangleBorder(borderRadius: AppVal.roundedLg),
      padding: const EdgeInsets.symmetric(vertical: 12),
      elevation: 0,
    );
  }

  static ButtonStyle primaryBtnGrey(BuildContext context) {
    final colors = context.myColors;
    
    return ElevatedButton.styleFrom(
      backgroundColor: colors.bgSub,
      foregroundColor: Colors.white,

      disabledBackgroundColor: colors.primary.withValues(alpha: 0.5),
      disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
      
      shape: RoundedRectangleBorder(borderRadius: AppVal.roundedLg),
      padding: const EdgeInsets.symmetric(vertical: 12),
      elevation: 0,
    );
  }


  // =============================================

  static ButtonStyle subBtn(BuildContext context) {
    final colors = context.myColors;
    
    return ElevatedButton.styleFrom(
      backgroundColor: colors.bgSub,
      foregroundColor: colors.greyWhite,

      side: BorderSide(color: colors.borderMain),

      disabledBackgroundColor: colors.bgSub.withValues(alpha: 0.5),
      disabledForegroundColor: colors.textMain.withValues(alpha: 0.5),

      elevation: 0,
    );
  }

  static ButtonStyle subBtnPoint(BuildContext context) {
    final colors = context.myColors;
    
    return ElevatedButton.styleFrom(
      backgroundColor: colors.primary.withOpacity(0.2),
      foregroundColor: colors.textMain,

      side: BorderSide(color: colors.primary),

      disabledBackgroundColor: colors.bgSub.withValues(alpha: 0.5),
      disabledForegroundColor: colors.textMain.withValues(alpha: 0.5),

      elevation: 0,
    );
  }

  static ButtonStyle subBtnRed(BuildContext context) {
    final colors = context.myColors;
    
    return ElevatedButton.styleFrom(
      backgroundColor: colors.error.withOpacity(0.2),
      foregroundColor: colors.error,

      side: BorderSide(color: colors.error),

      disabledBackgroundColor: colors.bgSub.withValues(alpha: 0.5),
      disabledForegroundColor: colors.textMain.withValues(alpha: 0.5),

      elevation: 0,
    );
  }
}