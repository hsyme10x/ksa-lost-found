import 'package:flutter/material.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/theme/values.dart';
import 'package:pingo/services/api.dart';
import 'package:pingo/widgets/snack_bar.dart';
import 'package:pingo/main.dart';
import 'package:pingo/screens/main/pages/notifications/report_view.dart';
import 'package:pingo/screens/main/pages/notifications/match_view.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List<dynamic>? _notifications;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _deleteNotification(int id, dynamic removedItem, int originalIndex) async {
    try {
      final response = await fetchData(
        method: 'POST',
        path: '/main/notifications/delete/$id',
        body: {},
      );
      
      if (response['success'] != true) {
        throw Exception('Delete failed');
      }
    } catch (e) {
      setState(() {
        _notifications!.insert(originalIndex, removedItem);
      });
      if (mounted) AppSnackBar.showError(context, 'Delete failed: $e');
    }
  }

  Future<void> _loadNotifications() async {
    try {
      final response = await fetchData(method: 'GET', path: '/main/notifications');
      if (response['success'] == true) {
        setState(() {
          _notifications = response['data'] ?? [];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) AppSnackBar.showError(context, 'Error: $e');
      setState(() => _isLoading = false);
    }
  }

  void _handleNotificationClick(Map<String, dynamic> item) {
    final String type = item['type'];
    final int? relatedId = item['relatedId'];

    switch (type) {
      case 'REPORT':
        if (relatedId != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ReportViewPage(postId: relatedId),
            ),
          );
        }
        break;
      case 'MATCH':
        if (relatedId != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MatchViewPage(matchId: relatedId),
            ),
          );
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.myColors;
    final l10n = context.l10n;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: colors.bgMain,
        body: Center(child: CircularProgressIndicator(color: colors.primary)),
      );
    }

    return Scaffold(
      backgroundColor: colors.bgMain,
      body: (_notifications == null || _notifications!.isEmpty)
          ? _buildEmptyState(colors, l10n)
          : ListView.builder(
              padding: const EdgeInsets.all(AppVal.p_md),
              itemCount: _notifications!.length,
              itemBuilder: (context, index) {
                final itemData = _notifications![index];
                
                String displayTitle = itemData['title'] ?? '';
                String displayMessage = itemData['message'] ?? '';

                final item = {
                  'id': itemData['id'],
                  'index': index,
                  'title': displayTitle,
                  'message': displayMessage,
                  'time': itemData['created_at'] ?? '',
                  'isRead': itemData['is_read'] == 1 || itemData['is_read'] == true,
                  'type': itemData['n_type'],
                  'relatedId': itemData['related_id'],
                };

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppVal.p_sm),
                  child: Dismissible(
                    key: Key('notification_${item['id']}'),
                    direction: DismissDirection.endToStart,
                    onDismissed: (direction) {
                      final removedItem = _notifications![index];
                      setState(() {
                        _notifications!.removeAt(index);
                      });

                      _deleteNotification(item['id'], removedItem, index);
                    },
                    background: _buildDeleteBackground(colors),
                    child: _buildNotificationItem(context, item, colors),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildDeleteBackground(dynamic colors) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.redAccent,
        borderRadius: BorderRadius.circular(AppVal.r_md),
      ),
      child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
    );
  }

  Widget _buildNotificationItem(BuildContext context, Map<String, dynamic> item, dynamic colors) {
    return Container(
      decoration: BoxDecoration(
        color: item['isRead'] ? colors.bgSub : colors.bgSub.withOpacity(0.8),
        borderRadius: BorderRadius.circular(AppVal.r_md),
        border: !item['isRead']
            ? Border.all(color: colors.primary.withOpacity(0.5), width: 1)
            : null,
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: item['isRead'] ? colors.bgSub : colors.primary.withOpacity(0.2),
          child: Icon(
            item['type'] == 'REPORT' ? Icons.info_outline : Icons.notifications_none,
            color: item['isRead'] ? colors.greyWhite : colors.primaryLight,
            size: 20,
          ),
        ),
        title: Text(item['title'], style: TextStyle(color: colors.textMain, fontWeight: FontWeight.bold)),
        subtitle: Text(item['message'], style: TextStyle(color: colors.textMain, fontSize: 13)),
        onTap: () async {
          if (!item['isRead']) {
            setState(() {
              _notifications![item['index']]['is_read'] = true;
            });
            
            fetchData(
              method: 'POST',
              path: '/main/notifications/read/${item['id']}',
              body: {},
            );
          }

          _handleNotificationClick(item);
        },
      ),
    );
  }

  Widget _buildEmptyState(dynamic colors, dynamic l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined, size: 60, color: colors.textMuted),
          const SizedBox(height: 16),
          Text(l10n.noNotifications, style: TextStyle(color: colors.textMuted, fontSize: 16)),
        ],
      ),
    );
  }
}