import 'package:flutter/material.dart';
import 'package:pingo/main.dart';
import 'package:pingo/widgets/lang_selector.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/services/token.dart';
import 'package:pingo/screens/main/pages/setting/delete_account.dart';
import 'package:pingo/services/launch_url.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.myColors;
    final String langCode = Localizations.localeOf(context).languageCode;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 40.0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Center(
              //   child: Padding(
              //     padding: const EdgeInsets.only(bottom: AppVal.p_lg),
              //     child: AppTextTheme.pageTitle(context, context.l10n.settings),
              //   ),
              // ),

              // const SizedBox(height: 20),

              // ============================== 언어

              _buildSectionTitle(context, context.l10n.lang),
              _buildSettingsGroup(
                context,
                children: [
                  ListTile(
                    leading: Icon(Icons.language, color: colors.secondary, size: 20),
                    title: Text(context.l10n.lang, style: TextStyle(fontSize: 16, color: colors.textMain)),
                    trailing: const LanguageSelector(),
                  ),
                ],
              ),

              const SizedBox(height: 32),
              
              // ============================== 디스플레이

              _buildSectionTitle(context, context.l10n.display),
              _buildSettingsGroup(
                context,
                children: [
                  ListTile(
                    leading: Icon(Icons.brightness_6, color: colors.secondary, size: 20),
                    title: Text(context.l10n.theme, style: TextStyle(color: colors.textMain)),
                    trailing: DropdownButton<ThemeMode>(
                      elevation: 0,
                      value: context.findAncestorStateOfType<MyAppState>()?.themeMode ?? ThemeMode.system,
                      dropdownColor: colors.bgSub,
                      underline: const SizedBox(),
                      items: [
                        DropdownMenuItem(value: ThemeMode.light, child: Text(context.l10n.lightMode)),
                        DropdownMenuItem(value: ThemeMode.dark, child: Text(context.l10n.darkMode)),
                        DropdownMenuItem(value: ThemeMode.system, child: Text(context.l10n.systemMode)),
                      ],
                      onChanged: (mode) {
                        if (mode != null) {
                          final state = context.findAncestorStateOfType<MyAppState>();
                          state?.changeTheme(mode);
                        }
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // ============================== 계정

              _buildSectionTitle(context, context.l10n.account),
              _buildSettingsGroup(
                context,
                children: [
                  _buildSettingTile(
                    context,
                    icon: Icons.logout,
                    title: context.l10n.logout,
                    onTap: () { AuthHelper.handleLogout(context); },
                  ),
                  _buildDivider(),
                  _buildDangerSettingTile(
                    context,
                    icon: Icons.delete_forever_outlined,
                    title: context.l10n.deleteAccount,
                    onTap: () {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => const DeleteAccountDialog(),
                      );
                    },
                  )
                ],
              ),

              const SizedBox(height: 32),

              // ============================== 앱 정보
              _buildSectionTitle(context, context.l10n.appInfo),
              _buildSettingsGroup(
                context,
                children: [
                  _buildSettingTile(
                    context,
                    icon: Icons.info_outline,
                    title: context.l10n.version,
                    trailing: Text('1.0.0', style: TextStyle(color: colors.textMuted)),
                  ),
                  _buildDivider(),
                  _buildSettingTile(
                    context,
                    icon: Icons.article_outlined,
                    title: context.l10n.termsOfService,
                    onTap: () {
                      final String mode = Theme.of(context).brightness == Brightness.dark ? 'dark' : 'light';
                      launchURL("https://jwp.db.or.kr/terms?lang=$langCode&mode=$mode");
                    }
                  ),
                  _buildDivider(),
                  _buildSettingTile(
                    context,
                    icon: Icons.privacy_tip_outlined,
                    title: context.l10n.privacyPolicy,
                    onTap: () {
                      final String mode = Theme.of(context).brightness == Brightness.dark ? 'dark' : 'light';
                      launchURL("https://jwp.db.or.kr/privacy?lang=$langCode&mode=$mode");
                    }
                  ),
                  _buildDivider(),
                  _buildSettingTile(
                    context,
                    icon: Icons.description_outlined,
                    title: context.l10n.licenses,
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: 'PINGO',
                      applicationVersion: '1.0.0',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              _buildFooter(colors),
            ],
          ),
        ),
      ),
    );
  }

  // =============================================

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: context.myColors.textMain,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // =============================================

  Widget _buildSettingsGroup(BuildContext context, {required List<Widget> children}) {
    final colors = context.myColors;
    return Card(
      elevation: 0,
      color: colors.bgMain,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: colors.borderMain.withOpacity(0.5)),
      ),
      child: Column(children: children),
    );
  }

  // =============================================

  Widget _buildSettingTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final colors = context.myColors;
    return ListTile(
      leading: Icon(icon, color: colors.secondary, size: 20),
      title: Text(title, style: TextStyle(color: colors.textMain)),
      trailing: trailing ?? Icon(Icons.chevron_right, color: colors.textMuted, size: 18),
      onTap: onTap,
    );
  }

  Widget _buildDangerSettingTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final colors = context.myColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: colors.error, size: 20),
        title: Text(title, style: TextStyle(color: colors.textMain)),
        trailing: trailing ?? Icon(Icons.chevron_right, color: colors.textMuted, size: 18),
        onTap: onTap,
      )
    );
  }

  // =============================================

  Widget _buildDivider() {
    return const Divider(height: 1, indent: 50, endIndent: 16);
  }

  // =============================================

  Widget _buildFooter(dynamic colors) {
    return Center(
      child: Opacity(
        opacity: 0.4,
        child: Column(
          children: [
            Image.asset(
              'assets/images/icon2.png',
              width: 60,
              height: 30,
              fit: BoxFit.cover,
              color: colors.textMuted, 
              colorBlendMode: BlendMode.srcIn, 
            ),
            SizedBox(height: 5),
            Text(
              '© 2026 Pingo. All rights reserved.',
              style: TextStyle(fontSize: 11, color: colors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}