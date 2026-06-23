import 'package:flutter/material.dart';
import 'package:pingo/main.dart';

extension LocationFormatter on BuildContext {
  String formatLocation(String? buildingKey, String? floorKey) {
    if (buildingKey == null || buildingKey == 'null') return '-';

    String buildingName;
    switch (buildingKey) {
      case 'main': buildingName = l10n.building_main; break;
      case 'tam': buildingName = l10n.building_tam; break;
      case 'hyeong': buildingName = l10n.building_hyeong; break;
      case 'chang': buildingName = l10n.building_chang; break;
      case 'ye': buildingName = l10n.building_ye; break;
      case 'gyeon': buildingName = l10n.building_gyeon; break;
      case 'jig': buildingName = l10n.building_jig; break;
      case 'other': buildingName = l10n.building_other; break;
      default: buildingName = buildingKey;
    }

    if (floorKey == null || floorKey == 'null' || floorKey.isEmpty) {
      return buildingName;
    }
    
    if (floorKey == 'other') {
      return '$buildingName ${l10n.floor_etc}';
    }
    
    return '$buildingName $floorKey';
  }
}

List<Map<String, String>> buildingKeyToLabelList(BuildContext context) {
  final l10n = context.l10n;
  return [
    {'key': 'main', 'label': l10n.building_main},
    {'key': 'tam', 'label': l10n.building_tam},
    {'key': 'hyeong', 'label': l10n.building_hyeong},
    {'key': 'chang', 'label': l10n.building_chang},
    {'key': 'ye', 'label': l10n.building_ye},
    {'key': 'gyeon', 'label': l10n.building_gyeon},
    {'key': 'jig', 'label': l10n.building_jig},
    {'key': 'other', 'label': l10n.building_other},
    {'key': 'unknown', 'label': l10n.iDontKnow},
  ];
}

String buildingKeyToLabel(BuildContext context, String? key) {
  final list = buildingKeyToLabelList(context);
  key = key ?? 'unknown';

  return list
      .firstWhere(
        (item) => item['key'] == key,
        orElse: () => {},
      )['label'] ?? '';
}