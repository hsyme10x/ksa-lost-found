import 'package:flutter/material.dart';
import 'package:pingo/main.dart';
import 'package:pingo/theme/components/index.dart';
import 'package:pingo/theme/values.dart';

class Page1 extends StatelessWidget {
  final int currentPage;
  final TextEditingController contentController;

  const Page1({
    super.key,
    required this.currentPage,
    required this.contentController,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppVal.p_md),
          child: Center(child: AppTextTheme.pageTitle(context, context.l10n.infoTitle)),
        ),

        // ============================================== 설명

        TextFormField(
          controller: contentController,
          maxLines: 8,
          decoration: AppTextInputTheme.decoration(context).copyWith(
            labelText: context.l10n.infoLabelContent,
            hintText: context.l10n.infoHintContent,
            alignLabelWithHint: true,
          ),
        ),
      ],
    ));
  }
}