import 'package:flutter/material.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/services/api.dart';
import 'package:pingo/main.dart';
import 'dart:async';
import 'package:pingo/screens/main/pages/home/publish/publish_view.dart';
import 'package:pingo/screens/main/pages/home/register/register_view.dart';
import 'package:pingo/theme/components/index.dart';
import 'package:pingo/widgets/snack_bar.dart';

class MatchViewPage extends StatefulWidget {
  final int matchId;
  const MatchViewPage({super.key, required this.matchId});

  @override
  State<MatchViewPage> createState() => _MatchViewPageState();
}

class _MatchViewPageState extends State<MatchViewPage> {
  late Future<Map<String, dynamic>> _matchDetailFuture;
  Map<String, dynamic>? _localData; // 서버 데이터를 로컬에서 관리
  bool _isResolveLoading = false;

  @override
  void initState() {
    super.initState();
    _matchDetailFuture = _fetchMatchDetail().then((data) {
      setState(() => _localData = data);
      return data;
    });
  }

  Future<Map<String, dynamic>> _fetchMatchDetail() async {
    try {
      final result = await fetchData(
        method: 'GET',
        path: '/main/notifications/match/view?post_id=${widget.matchId}',
      );

      if (result['success'] == true) {
        return result['data'] as Map<String, dynamic>;
      } else {
        throw Exception(result['message'] ?? 'Failed to load data.');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _resolveToggle(BuildContext context) async {
    if (_localData == null || _isResolveLoading) return;

    final int publishId = _localData!['publish_id'];
    final int registerId = _localData!['register_id'];
    final bool previousState = _localData!['resolved'] ?? false;
    final bool newState = !previousState;

    setState(() {
      _isResolveLoading = true;
      _localData!['resolved'] = newState; // UI 즉시 반영
    });

    try {
      await fetchData(
        method: 'POST',
        path: '/main/publish/resolve-toggle',
        body: {'post_id': publishId, 'resolved': newState},
      );
      await fetchData(
        method: 'POST',
        path: '/main/register/resolve-toggle',
        body: {'post_id': registerId, 'resolved': newState},
      );
      
      // AppSnackBar.showSuccess(context, newState ? context.l10n.resolved : context.l10n.markResolved);
    } catch (e) {
      // 실패 시 롤백
      setState(() => _localData!['resolved'] = previousState);
      AppSnackBar.showError(context, 'Error: $e');
    } finally {
      setState(() => _isResolveLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.myColors;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: colors.bgMain,
      appBar: AppBar(
        title: Text(l10n.newMatching, style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: colors.bgMain,
        foregroundColor: colors.textMain,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _matchDetailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && _localData == null) {
            return Center(child: CircularProgressIndicator(color: colors.primary));
          }
          if (_localData == null) return const Center(child: Text('Error or No Data'));

          final data = _localData!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                Icon(Icons.connect_without_contact, size: 80, color: colors.primary),
                const SizedBox(height: 16),
                Text(
                  l10n.foundSimilarItem,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.similarItemDetected,
                  style: TextStyle(color: colors.textMuted, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                // 내가 올린 분실물 링크 카드
                _buildMatchCard(
                  title: l10n.checkMyLost,
                  subtitle: data['publish_title'],
                  icon: Icons.search,
                  colors: colors,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => PublishViewPage(postId: data['publish_id'])),
                  ),
                ),

                const SizedBox(height: 16),
                const Icon(Icons.import_export, color: Colors.grey),
                const SizedBox(height: 16),

                // 발견된 습득물 링크 카드
                _buildMatchCard(
                  title: l10n.viewFoundItem,
                  subtitle: '${l10n.author}: ${data['reporter_info']}',
                  icon: Icons.front_hand_outlined,
                  isPrimary: true,
                  colors: colors,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => RegisterViewPage(postId: data['register_id'])),
                  ),
                ),

                const SizedBox(height: 40),
                Divider(color: colors.borderMain),
                const SizedBox(height: 20),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.access_time, size: 14, color: colors.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      data['created_at'],
                      style: TextStyle(color: colors.textMuted, fontSize: 12),
                    ),
                  ],
                )
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: _localData != null 
          ? _buildBottomButtons(_localData!, colors) 
          : null,
    );
  }

  Widget _buildMatchCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required dynamic colors,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isPrimary ? colors.primary.withOpacity(0.05) : colors.bgMain,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isPrimary ? colors.primary : colors.borderMain,
            width: isPrimary ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: isPrimary ? colors.primary : colors.borderMain,
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      color: isPrimary ? colors.primary : colors.textMuted,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButtons(Map<String, dynamic> data, dynamic colors) {
    final bool isResolved = data['resolved'] ?? false;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      decoration: BoxDecoration(
        color: colors.bgMain,
        border: Border(top: BorderSide(color: colors.borderMain)),
      ),
      child: ElevatedButton(
        style: isResolved 
            ? AppButtonTheme.subBtn(context) 
            : AppButtonTheme.subBtnPoint(context),
        onPressed: _isResolveLoading ? null : () => _resolveToggle(context),
        child: _isResolveLoading 
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : Text(isResolved ? context.l10n.resolved : context.l10n.markResolved),
      ),
    );
  }
}