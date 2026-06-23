import 'package:flutter/material.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/services/api.dart';
import 'package:pingo/widgets/snack_bar.dart';
import 'package:pingo/main.dart';
import 'dart:async';
import 'package:pingo/services/location_helper.dart';
import 'package:pingo/theme/components/index.dart';
import 'package:pingo/widgets/translate_button.dart';
import 'package:pingo/screens/main/pages/home/publish/report/multi_step_form.dart';

class PublishViewPage extends StatefulWidget {
  final int postId;
  const PublishViewPage({super.key, required this.postId});

  @override
  State<PublishViewPage> createState() => _PublishViewPageState();
}

class _PublishViewPageState extends State<PublishViewPage> {
  late Future<Map<String, dynamic>> _itemDetailFuture;
  Map<String, dynamic>? _localData;
  bool _isResolveLoading = false;
  bool _isTranslated = false;
  bool _isTranslating = false;

  Future<Map<String, dynamic>> _fetchItemDetail() async {
    try {
      final String langQuery = _isTranslated ? '&lang=en' : '';
      final result = await fetchData(
        method: 'GET',
        path: '/main/publish/view?post_id=${widget.postId}$langQuery',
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

  void _toggleTranslation() {
    setState(() {
      _isTranslated = !_isTranslated;
      _isTranslating = true; 
      
      _itemDetailFuture = _fetchItemDetail().then((data) {
        setState(() {
          _localData = data;
          _isTranslating = false;
        });
        return data;
      }).catchError((e) {
        setState(() => _isTranslating = false);
        AppSnackBar.showError(context, 'Error: $e');
        throw e;
      });
    });
  }

  Future<double> _getImageAspectRatio(String assetPath) async {
    final Completer<double> completer = Completer<double>();
    final Image image = Image.asset(assetPath);
    
    image.image.resolve(const ImageConfiguration()).addListener(
      ImageStreamListener(
        (ImageInfo info, bool _) {
          if (!completer.isCompleted) {
            completer.complete(info.image.width / info.image.height);
          }
        },
        onError: (exception, stackTrace) {
          if (!completer.isCompleted) {
            completer.completeError(exception);
          }
        },
      ),
    );
    return completer.future;
  }

  Future<void> _resolveToggle(BuildContext context) async {
    if (_localData == null || _isResolveLoading) return;

    final bool previousState = _localData!['resolved'] ?? false;

    setState(() {
      _localData!['resolved'] = !previousState;
    });

    try {
      final result = await fetchData(
        method: 'POST',
        path: '/main/publish/resolve-toggle',
        body: {
          'post_id': widget.postId,
          'resolved': !previousState,
        },
      );

      if (result['success'] != true) {
        throw Exception('Toggle failed');
      }
    } catch (e) {
      setState(() {
        _localData!['resolved'] = previousState;
      });
      AppSnackBar.showError(context, 'Error: $e');
    }
  }

  Future<void> _deletePost(BuildContext context) async {
    final colors = context.myColors;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.bgMain,
        title: Text(context.l10n.deletePost),
        content: Text(context.l10n.deleteConfirmMessage),
        actions: [
          TextButton(
            style: AppButtonTheme.subBtn(context),
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            style: AppButtonTheme.subBtnRed(context),
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final result = await fetchData(
        method: 'POST',
        path: '/main/publish/delete',
        body: {'post_id': widget.postId},
      );

      if (result['success'] == true) {
        AppSnackBar.showSuccess(context, context.l10n.postDeleted);
        Navigator.pop(context);
      } else {
        throw Exception(result['message']);
      }
    } catch (e) {
      AppSnackBar.showError(context, 'Error: $e');
    }
}

  @override
  void initState() {
    super.initState();
    _itemDetailFuture = _fetchItemDetail().then((data) {
      if (mounted) {
        setState(() => _localData = data);
      }
      return data;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final locale = Localizations.localeOf(context).languageCode;
      if (locale == 'en' && !_isTranslated) {
        _toggleTranslation();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.myColors;

    return Scaffold(
      backgroundColor: colors.bgMain,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: colors.bgMain,
        actions: [
          TranslateToggleButton(
            enabled: _isTranslated,
            loading: _isTranslating,
            onTap: _toggleTranslation,
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _itemDetailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && _localData == null) {
            return Center(child: CircularProgressIndicator(color: colors.primary));
          }
          if (_localData == null) return const Center(child: Text('NO DATA'));

          final data = _localData!;
          final String buildingKey = data['building'] ?? 'other';

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 이미지 영역
                if (data['images'] != null && (data['images'] as List).isNotEmpty)
                  _buildImageSection(data['images'], colors)
                else
                  const SizedBox(height: 20),

                // 메인 정보 섹션
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 상태 태그
                      _buildStatusBadge(data['resolved'] ?? false, colors),
                      const SizedBox(height: 12),
                      
                      // 제목
                      Text(
                        data['title'] ?? context.l10n.unkown,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // 작성자 및 시간 정보
                      Row(
                        children: [
                          CircleAvatar(radius: 12, backgroundColor: colors.borderMain, child: Icon(Icons.person, size: 16, color: colors.textMuted)),
                          const SizedBox(width: 8),
                          Text(data['author'] ?? '', style: TextStyle(color: colors.textMuted, fontWeight: FontWeight.w500)),
                          const Spacer(),
                          Text(data['created_at'] ?? '', style: TextStyle(color: colors.textMuted, fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                Divider(thickness: 4, color: colors.borderMain.withOpacity(0.5)),
                const SizedBox(height: 24),

                // 상세 내용 섹션
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle(context.l10n.description, Icons.notes_rounded, colors),
                      const SizedBox(height: 12),
                      Text(
                        data['content'] ?? '',
                        style: TextStyle(fontSize: 16, height: 1.6, color: colors.textMain),
                      ),
                      const SizedBox(height: 32),
                      
                      _buildSectionTitle(context.l10n.estimatedLocation, Icons.location_on_rounded, colors),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.borderMain.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.apartment, size: 20),
                            const SizedBox(width: 12),
                            Text(
                              buildingKeyToLabel(context, data['building']),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
      // 버튼을 하단에 고정
      bottomNavigationBar: _buildBottomButtons(colors),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, dynamic colors) {
    return Row(
      children: [
        Icon(icon, size: 18, color: colors.primary),
        const SizedBox(width: 6),
        Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: colors.primary)),
      ],
    );
  }

  Widget _buildStatusBadge(bool isResolved, dynamic colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isResolved ? colors.bgMain : colors.primary.withOpacity(0.4),
        border: Border.all(color: isResolved ? colors.borderMain : colors.primary),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isResolved ? context.l10n.resolved : context.l10n.searching,
        style: TextStyle(
          color: colors.textMain,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildImageSection(List images, dynamic colors) {
    return Container(
      height: 250,
      margin: const EdgeInsets.only(bottom: 24),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: images.length,
        itemBuilder: (context, index) {
          final fileName = images[index];
          final imageUrl = 'https://jwp.db.or.kr/images/$fileName';

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain, 
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 200,
                    color: colors.borderMain,
                    child: const Icon(Icons.image_not_supported_outlined),
                  ),
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomButtons(dynamic colors) {
    if (_localData == null) return const SizedBox.shrink();
    final data = _localData!;
    final bool isAuthor = data['is_author'] ?? false;
    final bool isResolved = data['resolved'] ?? false;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      decoration: BoxDecoration(
        color: colors.bgMain,
        border: Border(top: BorderSide(color: colors.borderMain)),
      ),
      child: isAuthor
          ? Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: isResolved 
                        ? AppButtonTheme.subBtn(context) 
                        : AppButtonTheme.subBtnPoint(context),
                    onPressed: () => _resolveToggle(context),
                    child: Text(isResolved ? context.l10n.resolved : context.l10n.markResolved),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  child: OutlinedButton(
                    style: AppButtonTheme.subBtnRed(context).copyWith(
                      padding: WidgetStateProperty.all(EdgeInsets.zero),
                    ),
                    onPressed: () => _deletePost(context),
                    child: const Icon(Icons.delete_outline, color: Colors.red),
                  ),
                ),
              ],
            )
          : (!isResolved
              ? ElevatedButton(
                  style: AppButtonTheme.subBtn(context),
                  onPressed: () => Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (_) => ReportFormPage(postId: widget.postId))
                  ),
                  child: Text(context.l10n.reportSimilarItem),
                )
              : const SizedBox.shrink()),
    );
  }
}
