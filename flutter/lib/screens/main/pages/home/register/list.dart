import 'package:flutter/material.dart';
import 'package:pingo/main.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/theme/components/index.dart';
import 'package:pingo/theme/values.dart';
import 'package:pingo/services/api.dart';
import 'package:pingo/services/location_helper.dart';
import 'package:pingo/widgets/snack_bar.dart';
import 'package:pingo/screens/main/pages/home/register/register_view.dart';
import 'dart:async';
import 'package:pingo/services/location_helper.dart';
import 'package:pingo/widgets/translate_button.dart';

class RegisterListPage extends StatefulWidget {
  const RegisterListPage({super.key});

  @override
  State<RegisterListPage> createState() => _RegisterListPageState();
}

class _RegisterListPageState extends State<RegisterListPage> {
  final ScrollController _scrollController = ScrollController();
  final List<dynamic> _lostItems = [];
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  int _page = 1;
  bool _isLoading = false;
  bool _hasMore = true;
  
  bool _hideResolved = true;
  String _sortBy = 'latest'; // latest, oldest, accuracy
  String _searchQuery = '';
  List<String> _selectedBuildings = [];
  List<String> _selectedFloors = [];

  bool _isTranslated = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final locale = Localizations.localeOf(context).languageCode;
      if (locale == 'en') {
        setState(() {
          _isTranslated = true; 
        });
        _resetAndFetch();
      } else {
        _fetchMoreItems();
      }
    });

    _scrollController.addListener(_onScroll);
  }

  // 필터 변경 시 리스트 초기화
  void _resetAndFetch() {
    setState(() {
      _lostItems.clear();
      _page = 1;
      _hasMore = true;
    });
    _fetchMoreItems();
  }

  void _onScroll() {
    if (_isLoading || !_hasMore) return;
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _fetchMoreItems();
    }
  }

  Future<void> _fetchMoreItems() async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);

    try {
      final String langCode = _isTranslated ? 'en' : 'ko';

      final queryParams = [
        'page=$_page',
        'hide_resolved=$_hideResolved',
        'sort=$_sortBy',
        if (_searchQuery.isNotEmpty) 'search=${Uri.encodeComponent(_searchQuery)}',
        if (_selectedBuildings.isNotEmpty) 'building=${_selectedBuildings.join(',')}',
        if (_selectedFloors.isNotEmpty) 'floor=${_selectedFloors.join(',')}',
        if (_isTranslated) 'lang=$langCode',
      ].join('&');

      final result = await fetchData(
        method: 'GET',
        path: '/main/register/list-info?$queryParams',
      );
      // print('/main/register/list-info?$queryParams');

      if (result['success'] == true) {
        final List<dynamic> newItems = result['data'];
        setState(() {
          _page++;
          _lostItems.addAll(newItems);
          if (newItems.length < 10) _hasMore = false;
        });
      }
    } catch (e) {
      AppSnackBar.showError(context, 'Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final colors = context.myColors;

    return Column(
      children: [
        _buildSearchBar(),
        _buildFilterBar(context),
        Expanded(
          child: RefreshIndicator(
            color: colors.primary,
            onRefresh: () async {
              _resetAndFetch();
            },
            child: _lostItems.isEmpty && !_isLoading
                ? Center(child: Text(context.l10n.noFounditems))
                : ListView.separated(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(AppVal.p_md),
                    itemCount: _lostItems.length + (_hasMore ? 1 : 0),
                    separatorBuilder: (context, index) => const SizedBox(height: AppVal.p_md),
                    itemBuilder: (context, index) {
                      if (index == _lostItems.length) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Center(child: CircularProgressIndicator(color: colors.primary)),
                        );
                      }
                      final item = _lostItems[index];
                      return _buildLostCard(
                        postId: item['id'] ?? 0,
                        context,
                        title: item['title'] ?? '',
                        displayLoc: context.formatLocation(item['building'], item['floor']), 
                        date: item['created_at'] ?? '',
                        isResolved: item['resolved'] ?? false,
                      );
                    },
                  ),
          )
        ),
      ],
    );
  }

  // ================================================================

  Widget _buildSearchBar() {
    final colors = context.myColors;

    return Padding(
      padding: const EdgeInsets.all(AppVal.p_md),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: context.l10n.search,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty 
            ? IconButton(
                icon: const Icon(Icons.clear), 
                onPressed: () {
                  _searchController.clear();
                  _searchQuery = '';
                  _resetAndFetch();
                }) 
            : null,
          filled: true,
          fillColor: colors.bgSub,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppVal.r_lg),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (value) {
          if (_debounce?.isActive ?? false) _debounce?.cancel();
          _debounce = Timer(const Duration(milliseconds: 500), () {
            _searchQuery = value;
            if (_searchQuery.isNotEmpty && _sortBy != 'accuracy') {
              _sortBy = 'accuracy'; // 검색어 입력 시 자동으로 정확도순 
            }
            _resetAndFetch();
          });
        },
      ),
    );
  }

  // ================================================================

  Widget _buildFilterBar(BuildContext context) {
    final colors = context.myColors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppVal.p_md, 0, AppVal.p_md, AppVal.p_md),
      child: Row(
        children: [
          _buildSortButton(context),
          const SizedBox(width: 8),
          _buildFilterButton(context),
          const SizedBox(width: 8),
          TranslateToggleButton(
            enabled: _isTranslated,
            loading: false,
            onTap: () {
              setState(() {
                _isTranslated = !_isTranslated;
              });
              _resetAndFetch();
            },
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              setState(() => _hideResolved = !_hideResolved);
              _resetAndFetch();
            },
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    activeColor: colors.primary,
                    checkColor: Colors.white,
                    value: _hideResolved,
                    onChanged: (val) {
                      setState(() => _hideResolved = val!);
                      _resetAndFetch();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text(context.l10n.hideResolved, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================

  Widget _buildSortButton(BuildContext context) {
    String sortLabel = context.l10n.sort;
    final colors = context.myColors;
    if (_sortBy == 'latest') sortLabel = context.l10n.sortLatest;
    if (_sortBy == 'oldest') sortLabel = context.l10n.sortOldest;
    if (_sortBy == 'accuracy') sortLabel = context.l10n.sortAccuracy;

    return IconButton(
      style: AppButtonTheme.subBtn(context),
      onPressed: () {
        showModalBottomSheet(
          backgroundColor: colors.bgSub,
          context: context,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          builder: (_) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.bolt),
                  title: Text(context.l10n.sortLatest), 
                  onTap: () { _sortBy = 'latest'; Navigator.pop(context); _resetAndFetch(); }
                ),
                ListTile(
                  leading: const Icon(Icons.history),
                  title: Text(context.l10n.sortOldest), 
                  onTap: () { _sortBy = 'oldest'; Navigator.pop(context); _resetAndFetch(); }
                ),
                ListTile(
                  leading: const Icon(Icons.search),
                  title: Text(context.l10n.sortAccuracy), 
                  onTap: () { _sortBy = 'accuracy'; Navigator.pop(context); _resetAndFetch(); }
                ),
              ],
            ),
          ),
        );
      },
      icon: const Icon(Icons.sort, size: 24),
    );
  }

  // ================================================================

  Widget _buildFilterButton(BuildContext context) {
  final buildings = buildingKeyToLabelList(context);
  final colors = context.myColors;
  final bool isFiltered = _selectedBuildings.isNotEmpty || _selectedFloors.isNotEmpty;

  return IconButton(
    style: (isFiltered) ? AppButtonTheme.subBtnPoint(context) : AppButtonTheme.subBtn(context),
    onPressed: () {
      showModalBottomSheet(
        backgroundColor: colors.bgSub,
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))
        ),
        builder: (_) => StatefulBuilder(
          builder: (context, setModalState) => DraggableScrollableSheet(
            initialChildSize: 0.5,
            maxChildSize: 0.9,
            expand: false,
            builder: (_, controller) => ListView(
              controller: controller,
              padding: const EdgeInsets.all(20),
              children: [
                Text(context.l10n.filter, 
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Divider(),
                
                // ============================== 건물 선택
                ListTile(title: Text(context.l10n.selectBuilding, 
                    style: const TextStyle(fontWeight: FontWeight.bold))),
                Wrap(
                  spacing: 8,
                  children: buildings.map((b) {
                    final bool isSelected = _selectedBuildings.contains(b['key']);
                    return ChoiceChip(
                      label: Text(b['label']!),
                      selected: isSelected,
                      backgroundColor: colors.bgSub,
                      selectedColor: colors.primary.withOpacity(0.2),
                      checkmarkColor: colors.primary,
                      labelStyle: TextStyle(
                        color: isSelected ? colors.primary : colors.textMain,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (val) {
                        setState(() {
                          val ? _selectedBuildings.add(b['key']!) 
                              : _selectedBuildings.remove(b['key']!);
                        });
                        setModalState(() {}); 
                        _resetAndFetch(); 
                      },
                    );
                  }).toList(),
                ),
                
                const SizedBox(height: 20),

                // ============================== 층 선택

                ListTile(title: Text(context.l10n.selectFloor, 
                    style: const TextStyle(fontWeight: FontWeight.bold))),
                Wrap(
                  spacing: 8,
                  children: ['1F', '2F', '3F', '4F', '5F', '6F', '7F', '8F'].map((f) {
                    final bool isSelected = _selectedFloors.contains(f);
                    return ChoiceChip(
                      label: Text(f),
                      selected: isSelected,
                      backgroundColor: colors.bgSub,
                      selectedColor: colors.primary.withOpacity(0.2),
                      checkmarkColor: colors.primary,
                      labelStyle: TextStyle(
                        color: isSelected ? colors.primary : colors.textMain,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (val) {
                        setState(() {
                          val ? _selectedFloors.add(f) : _selectedFloors.remove(f);
                        });
                        setModalState(() {});
                        _resetAndFetch();
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      );
    },
    icon: const Icon(Icons.filter_list, size: 24,),
  );
}

  // ================================================================

  Widget _buildLostCard(BuildContext context, {
    required int postId,
    required String title,
    required String date,
    required String displayLoc,
    required bool isResolved,
  }) {
    final colors = context.myColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Stack(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RegisterViewPage(postId: postId))),
              borderRadius: BorderRadius.circular(AppVal.r_lg),
              child: Container(
                padding: const EdgeInsets.all(AppVal.p_lg),
                decoration: BoxDecoration(
                  color: colors.bgSub,
                  borderRadius: BorderRadius.circular(AppVal.r_lg),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isResolved ? colors.textMuted : colors.textMain,
                        decoration: isResolved ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: AppVal.p_sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.location_on, color: colors.textMuted, size: 14),
                            const SizedBox(width: 4),
                            Text(displayLoc, style: TextStyle(color: colors.textMuted, fontSize: 13)),
                          ],
                        ),
                        Text(date, style: TextStyle(color: colors.textMuted, fontSize: 13)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isResolved)
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: colors.primary.withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(Icons.check, color: colors.primary, size: 16),
              ),
            ),
        ],
      ),
    );
  }
}
