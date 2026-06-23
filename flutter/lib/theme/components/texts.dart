import 'package:flutter/material.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/theme/values.dart';

class AppTextTheme {
  static Widget pageTitle(BuildContext context, String text) {
    final colors = context.myColors;

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppVal.p_sm),
        decoration: BoxDecoration(
          // const 제거: 런타임에 결정되는 colors.primary 사용
          border: Border(bottom: BorderSide(color: colors.primary, width: 5)),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: colors.textMain, // 다크모드 시 밝은 색으로 자동 전환
          )
        ),
      )
    );
  }

  static Widget hyperLink(
    BuildContext context, {
    required String staticText,
    required String actionText,
    required VoidCallback onPressed
  }) {
    final colors = context.myColors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          staticText,
          style: TextStyle(color: colors.textMuted),
        ),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            minimumSize: Size.zero,
            padding: const EdgeInsets.only(left: 8),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            actionText,
            style: TextStyle(
              color: colors.primary,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
              decorationColor: colors.primary,
              decorationThickness: 2,
            ),
          ),
        ),
      ],
    );
  }
}