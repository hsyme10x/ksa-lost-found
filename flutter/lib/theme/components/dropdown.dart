import 'package:flutter/material.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/theme/values.dart';
import 'package:pingo/theme/components/text_input.dart';

class AppDropdownTheme {
  static InputDecoration decoration(BuildContext context, {String? labelText, IconData? prefixIcon}) {
    return AppTextInputTheme.decoration(context).copyWith(
      labelText: labelText,
      prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
    );
  }

  static Widget dropdownStyle({
    required BuildContext context,
    required String? value,
    required String hint,
    required List<String> items,
    required Function(String?) onChanged,
    String? labelText,
    IconData? prefixIcon,
    String? Function(String?)? validator,
    AutovalidateMode? autovalidateMode,
  }) {
    final colors = context.myColors;

    return DropdownButtonFormField<String>(
      value: value,
      hint: Text(hint),
      decoration: decoration(context, labelText: labelText, prefixIcon: prefixIcon),
      
      autovalidateMode: autovalidateMode ?? AutovalidateMode.onUserInteraction,

      borderRadius: AppVal.roundedLg,
      dropdownColor: colors.bgMain,
      icon: Icon(Icons.expand_more, color: colors.primary),
      isExpanded: true,
      
      style: TextStyle(color: colors.textMain, fontSize: 16),
      
      items: items.map((item) => DropdownMenuItem(
        value: item,
        child: Text(item),
      )).toList(),
      
      onChanged: onChanged,
      validator: validator,
    );
  }
}