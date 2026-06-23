import 'package:flutter/material.dart';
import 'package:pingo/main.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/screens/main/pages/home/register/register_found.dart';
import 'package:pingo/screens/main/pages/home/publish/publish_lost.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.myColors;

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            color: colors.bgSub,
            child: TabBar(
              dividerColor: Colors.transparent,
              indicator: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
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
                Tab(text: context.l10n.tabFoundTitle),
                Tab(text: context.l10n.tabLostTitle),
              ],
              labelStyle: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          
          const Expanded(
            child: TabBarView(
              children: [
                RegisterPage(),
                PublishPage(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
