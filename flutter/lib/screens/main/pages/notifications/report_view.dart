import 'package:flutter/material.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/services/api.dart';
import 'package:pingo/widgets/snack_bar.dart';
import 'package:pingo/main.dart';
import 'dart:async';
import 'package:pingo/services/location_helper.dart';
import 'package:pingo/widgets/translate_button.dart';
import 'package:pingo/screens/main/pages/home/publish/publish_view.dart';

class ReportViewPage extends StatefulWidget {
  final int postId;
  const ReportViewPage({super.key, required this.postId});

  @override
  State<ReportViewPage> createState() => _ReportViewPageState();
}

class _ReportViewPageState extends State<ReportViewPage> {
  late Future<Map<String, dynamic>> _itemDetailFuture;
  Map<String, dynamic>? _localData;
  bool _isTranslated = false;
  bool _isTranslating = false;

  Future<Map<String, dynamic>> _fetchItemDetail() async {
    final String langQuery = _isTranslated ? '&lang=en' : '';

    try {
      final result = await fetchData(
        method: 'GET',
        path: '/main/notifications/report/view?post_id=${widget.postId}$langQuery',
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

  @override
  void initState() {
    super.initState();
    _itemDetailFuture = _fetchItemDetail().then((data) {
      setState(() => _localData = data);
      return data;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.myColors;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: colors.bgMain,
      appBar: AppBar(
        title: Text(l10n.newReport, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: colors.bgMain,
        foregroundColor: colors.textMain,
        elevation: 0,
        centerTitle: true,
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
          } else if (snapshot.hasError && _localData == null) {
            return const Center(child: Text('Error'));
          } 
          
          if (_localData == null) {
            return const Center(child: Text('NO DATA'));
          }

          final data = _localData!; 
          final int originalPostId = data['post_id'] ?? 0;
          final String? mapPath = data['map_path'];
          final String buildingKey = data['building'] ?? 'other';
          final String? floorKey = data['floor'];
          final String displayLoc = context.formatLocation(buildingKey, floorKey);
          
          final pinOffset = data['pin_offset'];
          final double relX = (pinOffset != null ? pinOffset['x'] : 0.0).toDouble();
          final double relY = (pinOffset != null ? pinOffset['y'] : 0.0).toDouble();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                Icon(Icons.campaign_outlined, size: 80, color: colors.primary),
                const SizedBox(height: 16),
                Text(
                  l10n.notificationReportIntro(data['author'] ?? context.l10n.unkown),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Divider(color: colors.borderMain),
                const SizedBox(height: 32),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.notes_rounded, size: 18, color: colors.primary),
                        const SizedBox(width: 6),
                        Text(context.l10n.description, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: colors.primary)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      data['content'],
                      style: TextStyle(fontSize: 16, height: 1.6, color: colors.textMain),
                    ),
                    const SizedBox(height: 32),
                  ]
                ),

                _buildActionCard(
                  title: l10n.notificationReportViewOriginal,
                  subtitle: data['publish_title'] ?? l10n.unkown,
                  icon: Icons.link,
                  colors: colors,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => PublishViewPage(postId: originalPostId)),
                  ),
                ),

                const SizedBox(height: 32),
                Divider(color: colors.borderMain),
                const SizedBox(height: 32),

                // 위치 정보
                Row(
                  children: [
                    Icon(Icons.location_on, color: colors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      displayLoc,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                if (mapPath != null)
                  FutureBuilder<double>(
                    future: _getImageAspectRatio(mapPath),
                    builder: (context, ratioSnapshot) {
                      if (ratioSnapshot.connectionState == ConnectionState.waiting) {
                        return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
                      }
                      final double aspectRatio = ratioSnapshot.hasError ? 1.77 : (ratioSnapshot.data ?? 1.77);

                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final double width = constraints.maxWidth;
                          final double height = width / aspectRatio;
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: colors.borderMain),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Stack(
                                children: [
                                  Image.asset(
                                    mapPath,
                                    width: width,
                                    height: height,
                                    fit: BoxFit.fill,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      height: 200,
                                      color: Colors.grey[200],
                                      child: const Center(child: Icon(Icons.image_not_supported_outlined)),
                                    ),
                                  ),
                                  Positioned(
                                    left: (relX * width) - 15, 
                                    top: (relY * height) - 30,
                                    child: const Icon(Icons.location_on, color: Colors.red, size: 30),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),

                if (data['location_desc'] != null) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      data['location_desc'],
                      style: TextStyle(color: colors.textMuted, fontSize: 14),
                    ),
                  ),
                ],

                const SizedBox(height: 32),

                // 이미지 리스트
                if (data['images'] != null && (data['images'] as List).isNotEmpty) ...[
                  SizedBox(
                    height: 250,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: (data['images'] as List).length,
                      itemBuilder: (context, index) {
                        final fileName = data['images'][index];
                        final imageUrl = 'https://jwp.db.or.kr/images/$fileName';
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.network(
                              imageUrl,
                              width: 200,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                width: 150,
                                color: colors.borderMain,
                                child: const Icon(Icons.image_not_supported_outlined),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],

                const SizedBox(height: 40),
                Divider(color: colors.borderMain),
                const SizedBox(height: 20),
                
                // 하단 정보
                Wrap(
                  spacing: 20,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildFooterInfo(Icons.person, data['author'] ?? l10n.unkown, colors),
                    _buildFooterInfo(Icons.access_time, data['created_at'] ?? '', colors),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required dynamic colors,
    required VoidCallback onTap,
    bool isPrimary = true,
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

  Widget _buildFooterInfo(IconData icon, String text, dynamic colors) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: colors.textMuted),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(color: colors.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}