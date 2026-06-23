import 'package:flutter/material.dart';
import 'package:pingo/main.dart';
import 'package:pingo/theme/components/index.dart';
import 'package:pingo/theme/values.dart';

class Page1 extends StatelessWidget {
  final int currentPage;
  final TextEditingController titleController;
  final TextEditingController contentController;

  const Page1({
    super.key,
    required this.currentPage,
    required this.titleController,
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

        // ============================================== 제목

        TextFormField(
          controller: titleController,
          decoration: AppTextInputTheme.decoration(context).copyWith(
            labelText: context.l10n.infoLabelTitle,
            hintText: context.l10n.infoHintTitle,
          ),
          validator: (val) {
            if (currentPage != 1) return null;
            if (val == null || val.isEmpty) {
              return context.l10n.infoErrorTitle;
            }
            return null;
          },
        ),
        const SizedBox(height: 20),

        // ============================================== 설명

        TextFormField(
          controller: contentController,
          maxLines: 8,
          decoration: AppTextInputTheme.decoration(context).copyWith(
            labelText: context.l10n.infoLabelContent,
            hintText: context.l10n.infoHintContent,
            alignLabelWithHint: true,
          ),
          validator: (val) {
            if (currentPage != 1) return null;
            // if (val == null || val.isEmpty) {
            //   return context.l10n.infoErrorContent;
            // }
            return null;
          },
        ),
      ],
    ));
  }
}