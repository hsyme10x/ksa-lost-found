import 'package:flutter/material.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/theme/components/index.dart';

class TranslateToggleButton extends StatelessWidget {
  final bool enabled;
  final bool loading;
  final VoidCallback onTap;

  const TranslateToggleButton({
    super.key,
    required this.enabled,
    required this.loading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.myColors;

    return IconButton(
      style: enabled
        ? AppButtonTheme.subBtnPoint(context)
        : AppButtonTheme.subBtn(context),
      icon: loading
          ? SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.greyWhite,
              ),
            )
          : Icon(
              Icons.translate,
              color: colors.greyWhite,
            ),
      onPressed: onTap,
    );
  }
}