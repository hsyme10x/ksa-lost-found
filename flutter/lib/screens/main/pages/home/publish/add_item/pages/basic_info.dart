import 'package:flutter/material.dart';
import 'package:pingo/main.dart';
import 'package:pingo/theme/components/index.dart';
import 'package:pingo/theme/values.dart';
import 'package:pingo/services/location_helper.dart';

class Page1 extends StatelessWidget {
  final int currentPage;
  final TextEditingController titleController;
  final TextEditingController contentController;
  final String? selectedBuilding; 
  final Function(String?) onBuildingChanged;

  const Page1({
    super.key,
    required this.currentPage,
    required this.titleController,
    required this.contentController,
    required this.selectedBuilding,
    required this.onBuildingChanged,
  });

  Map<String, String> _getBuildingMap(BuildContext context) {
    return {
      'main': context.l10n.building_main,
      'tam': context.l10n.building_tam,
      'hyeong': context.l10n.building_hyeong,
      'chang': context.l10n.building_chang,
      'ye': context.l10n.building_ye,
      'gyeon': context.l10n.building_gyeon,
      'jig': context.l10n.building_jig,
      'other': context.l10n.building_other,
      'unknown': context.l10n.iDontKnow,
    };
  }

  @override
  Widget build(BuildContext context) {
    final buildingMap = _getBuildingMap(context);
    final reverseBuildingMap = buildingMap.map((k, v) => MapEntry(v, k));

    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppVal.p_md),
            child: Center(child: AppTextTheme.pageTitle(context, context.l10n.infoTitle)),
          ),

          // =========================================

          TextFormField(
            controller: titleController,
            decoration: AppTextInputTheme.decoration(context).copyWith(
              labelText: context.l10n.infoLabelTitle,
              hintText: context.l10n.infoHintTitle,
            ),
            validator: (val) {
              if (currentPage != 1) return null;
              if (val == null || val.isEmpty) return context.l10n.infoErrorTitle;
              return null;
            },
          ),
          const SizedBox(height: 20),

          // =========================================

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
              if (val == null || val.isEmpty) return context.l10n.infoErrorContent;
              return null;
            },
          ),
          const SizedBox(height: 20),

          // =========================================
          
          AppDropdownTheme.dropdownStyle(
            context: context,
            labelText: context.l10n.expectedLocation,
            prefixIcon: Icons.location_on_outlined,
            hint: context.l10n.hintBuilding,
            value: selectedBuilding != null ? buildingMap[selectedBuilding] : null,
            items: buildingMap.values.toList(),
            onChanged: (val) {
              final englishKey = reverseBuildingMap[val];
              onBuildingChanged(englishKey);
            },
            validator: (val) {
              if (currentPage != 1) return null;
              if (val == null || val.isEmpty) return context.l10n.errorBuilding;
              return null;
            },
          ),
        ],
      ),
    );
  }
}