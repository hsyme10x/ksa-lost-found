import 'package:flutter/material.dart';
import 'package:pingo/main.dart';
import 'package:pingo/theme/components/index.dart';
import 'package:pingo/theme/values.dart';

class Page2 extends StatefulWidget {
  final int currentPage;
  final TextEditingController descController;
  final Function(String?) onBuildingChanged;
  final Function(String?) onFloorChanged;
  final Function(Offset?) onPinChanged;

  const Page2({
    super.key,
    required this.currentPage,
    required this.descController,
    required this.onBuildingChanged,
    required this.onFloorChanged,
    required this.onPinChanged,
  });

  @override
  State<Page2> createState() => _Page2State();
}

class _Page2State extends State<Page2> {
  final GlobalKey _imageKey = GlobalKey();

  String? _currentBuilding;
  String? _currentFloor;
  Offset? _currentPin;
  bool _isDragging = false; // 돋보기 표시 여부 제어

  final Map<String, List<String>> _buildingData = {
    'main': ['1F', '2F', '3F', 'other'],
    'tam': ['1F', '2F', '3F', '4F', '5F', 'other'],
    'hyeong': ['1F', '2F', '3F', '4F', 'other'],
    'chang': ['1F', '2F', '3F', '4F', '5F', '6F', '7F', '8F', 'other'],
    'ye': ['2F', '3F', '4F', '5F', 'other'],
    'gyeon': ['2F', '3F', '4F', '5F', 'other'],
    'jig': ['2F', '3F', '4F', 'other'],
    'other': [],
  };

  Map<String, String> _getBuildingMap(BuildContext context) {
    return {
      'main': context.l10n.building_main,
      'tam': context.l10n.building_tam,
      'hyeong': context.l10n.building_hyeong,
      'chang': context.l10n.building_chang,
      'ye': context.l10n.building_ye,
      'gyeon': context.l10n.building_gyeon,
      'jig': context.l10n.building_jig,
      'other': context.l10n.building_other,
    };
  }

  bool get _shouldShowImage {
    if (_currentBuilding == null) return false;
    final floors = _buildingData[_currentBuilding];
    if (floors == null || floors.isEmpty) return true;
    if (_currentFloor == 'other') return false;
    return _currentFloor != null;
  }

  void _handleTap(Offset localPos) {
    final RenderBox? renderBox = _imageKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final size = renderBox.size;
    double dx = localPos.dx.clamp(0.0, size.width);
    double dy = localPos.dy.clamp(0.0, size.height);

    setState(() {
      _currentPin = Offset(dx, dy);
    });

    widget.onPinChanged(Offset(dx / size.width, dy / size.height));
  }

  @override
  Widget build(BuildContext context) {
    final buildingMap = _getBuildingMap(context);
    final reverseBuildingMap = buildingMap.map((k, v) => MapEntry(v, k));

    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppVal.p_md),
            child: Center(child: AppTextTheme.pageTitle(context, context.l10n.locationInfo)),
          ),

          AppDropdownTheme.dropdownStyle(
            context: context,
            labelText: context.l10n.selectBuilding,
            prefixIcon: Icons.business,
            hint: context.l10n.hintBuilding,
            value: _currentBuilding != null ? buildingMap[_currentBuilding] : null,
            items: buildingMap.values.toList(),
            onChanged: (val) {
              final englishKey = reverseBuildingMap[val];
              setState(() {
                _currentBuilding = englishKey;
                _currentFloor = null;
                _currentPin = null;
              });
              widget.onBuildingChanged(englishKey);
              widget.onFloorChanged(null);
              widget.onPinChanged(null);
            },
            validator: (val) {
              if (widget.currentPage != 2) return null;
              if (val == null || val.isEmpty) return context.l10n.errorBuilding;
              return null;
            },
          ),
          const SizedBox(height: 16),

          if (_currentBuilding != null && (_buildingData[_currentBuilding]?.isNotEmpty ?? false))
            AppDropdownTheme.dropdownStyle(
              context: context,
              labelText: context.l10n.selectFloor,
              prefixIcon: Icons.layers_outlined,
              hint: context.l10n.hintFloor,
              items: _buildingData[_currentBuilding]!.map((f) => f == 'other' ? context.l10n.floor_etc : f).toList(),
              value: _currentFloor == 'other' ? context.l10n.floor_etc : _currentFloor,
              onChanged: (val) {
                final floorValue = val == context.l10n.floor_etc ? 'other' : val;
                setState(() => _currentFloor = floorValue);
                widget.onFloorChanged(floorValue);
              },
              validator: (val) {
                if (widget.currentPage != 2) return null;
                if (_buildingData[_currentBuilding]!.isNotEmpty && val == null) return context.l10n.errorFloor;
                return null;
              },
            ),

          const SizedBox(height: 50),

          if (_shouldShowImage)
            Column(
              children: [
                Text(context.l10n.touchPin),
                const SizedBox(height: 10),
                GestureDetector(
                  onPanStart: (details) {
                    setState(() => _isDragging = true);
                    _handleTap(details.localPosition);
                  },
                  onPanUpdate: (details) => _handleTap(details.localPosition),
                  onPanEnd: (_) => setState(() => _isDragging = false),
                  onTapDown: (details) => _handleTap(details.localPosition),
                  onTapUp: (_) => setState(() => _isDragging = false),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Image.asset(
                        _currentFloor != null
                            ? 'assets/images/maps/${_currentBuilding}_$_currentFloor.png'
                            : 'assets/images/maps/$_currentBuilding.png',
                        key: _imageKey,
                        width: double.infinity,
                        fit: BoxFit.fitWidth,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: double.infinity,
                          height: 200,
                          color: Colors.grey[500],
                          child: const Center(child: Icon(Icons.image_not_supported_outlined)),
                        ),
                      ),

                      if (_currentPin != null)
                        Positioned(
                          left: _currentPin!.dx - 15,
                          top: _currentPin!.dy - 30,
                          child: const Icon(Icons.location_on, color: Colors.red, size: 30),
                        ),

                      if (_isDragging && _currentPin != null)
                        Positioned(
                          left: _currentPin!.dx - 50,
                          top: _currentPin!.dy - 150,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              RawMagnifier(
                                decoration: MagnifierDecoration(
                                  shape: CircleBorder(
                                    side: BorderSide(color: Colors.grey.shade400, width: 2),
                                  ),
                                ),
                                size: const Size(100, 100),
                                magnificationScale: 1.5,
                                focalPointOffset: const Offset(0, 100),
                              ),
                            ],
                          ),
                        ),
                    ],
                  )
                ),
              ],
            ),
          const SizedBox(height: 20),

          TextFormField(
            controller: widget.descController,
            decoration: AppTextInputTheme.decoration(context).copyWith(
              labelText: context.l10n.detailLocation,
            ),
            maxLines: 3,
          ),
        ],
      ),
    );
  }
}