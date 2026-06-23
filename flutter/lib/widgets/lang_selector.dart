import 'package:flutter/material.dart';
import 'package:pingo/main.dart';
import 'package:pingo/theme/colors.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pingo/services/api.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  Future<void> _handleLocaleChange(BuildContext context, String langCode) async {
    MyApp.setLocale(context, Locale(langCode));

    const storage = FlutterSecureStorage();
    String? token = await storage.read(key: 'jwt_token');

    if (token != null) {
      try {
        await fetchData(
          method: 'POST',
          path: '/user/settings',
          body: {'language': langCode},
        );
      } catch (e) {
        print('서버 언어 설정 업데이트 실패 (무시하고 로컬 유지): $e');
      }
    }
    
    await storage.write(key: 'user_lang', value: langCode);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.myColors;
    final currentLocale = Localizations.localeOf(context);
    final isKorean = currentLocale.languageCode == 'ko';

    return Container(
      height: 36,
      width: 96,
      decoration: BoxDecoration(
        color: colors.bgMain,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: colors.borderMain, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          _buildTab(
            context,
            label: '한',
            isSelected: isKorean,
            onTap: () => _handleLocaleChange(context, 'ko'),
          ),
          Container(
            width: 1,
            height: 36,
            color: colors.borderMain,
          ),
          _buildTab(
            context,
            label: 'EN',
            isSelected: !isKorean,
            onTap: () => _handleLocaleChange(context, 'en'),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final colors = context.myColors;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isSelected ? null : onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? colors.primary : Colors.transparent,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.white : colors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
