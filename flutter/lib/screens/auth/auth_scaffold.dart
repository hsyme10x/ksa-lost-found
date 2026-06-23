import 'package:flutter/material.dart';
import 'package:pingo/main.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/services/token.dart';
import 'package:pingo/screens/auth/pages/signup.dart';
import 'package:pingo/screens/auth/pages/login.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      bool loggedIn = await AuthHelper.isLoggedIn();
      if (loggedIn && mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.myColors;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('PINGO'),
          backgroundColor: colors.primary,
          foregroundColor: AppColors.dark.textMain,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(50),
            child: Container(
              color: colors.bgSub,
              child: TabBar(
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  border: Border(
                    bottom: BorderSide(
                      color: colors.primary,
                      width: 4,
                    ),
                  ),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: colors.textMain,
                unselectedLabelColor: colors.textMuted,
                tabs: [
                  Tab(text: context.l10n.login),
                  Tab(text: context.l10n.signup),
                ],
                labelStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        body: const TabBarView(
          children: [LoginPage(), SignUpPage()],
        ),
      ),
    );
  }
}