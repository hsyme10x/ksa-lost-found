import 'package:flutter/material.dart';
import 'package:pingo/main.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/services/token.dart';
import 'package:pingo/screens/main/pages/home/home_main.dart';
import 'package:pingo/screens/main/pages/profile/profile_index.dart';
import 'package:pingo/screens/main/pages/setting/setting.dart';
import 'package:pingo/theme/values.dart';
import 'package:pingo/screens/main/pages/notifications/notifications_index.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AuthHelper.checkAuth(context);
    });
  }

  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    HomeScreen(),
    NotificationScreen(),
    ProfileScreen(),
    SettingsScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.myColors;

    return Scaffold(
      body: SafeArea(child: _widgetOptions.elementAt(_selectedIndex)),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppVal.p_md, vertical: AppVal.p_sm),
        color: colors.bgSub, 
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0, 
          type: BottomNavigationBarType.fixed,
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(_selectedIndex == 0 ? Icons.home : Icons.home_outlined), 
              label: context.l10n.home,
            ),
            BottomNavigationBarItem(
              icon: Icon(_selectedIndex == 1 ? Icons.notifications : Icons.notifications_outlined), 
              label: context.l10n.notification,
            ),
            BottomNavigationBarItem(
              icon: Icon(_selectedIndex == 2 ? Icons.person : Icons.person_outline), 
              label: context.l10n.profile,
            ),
            BottomNavigationBarItem(
              icon: Icon(_selectedIndex == 3 ? Icons.settings : Icons.settings_outlined), 
              label: context.l10n.settings,
            ),
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: colors.textMain,
          unselectedItemColor: colors.textMain,
          selectedLabelStyle: TextStyle(color: colors.textMain),
          unselectedLabelStyle: TextStyle(color: colors.textMain),
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}