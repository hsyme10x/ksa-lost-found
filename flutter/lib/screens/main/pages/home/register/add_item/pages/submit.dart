import 'package:flutter/material.dart';
import 'package:pingo/main.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/theme/values.dart';
import 'package:pingo/theme/components/index.dart';
import 'package:pingo/widgets/snack_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pingo/services/api.dart';

class FinalConfirmationPage extends StatefulWidget {
  final TextEditingController titleController;
  final TextEditingController contentController;
  final String? building;
  final String? floor;
  final TextEditingController locationDesc;
  final Offset? pinOffset;
  final List<dynamic> images;

  const FinalConfirmationPage({
    super.key,
    required this.titleController,
    required this.contentController,
    required this.building,
    required this.floor,
    required this.locationDesc,
    required this.pinOffset,
    required this.images,
  });

  @override
  State<FinalConfirmationPage> createState() => _FinalConfirmationPageState();
}

class _FinalConfirmationPageState extends State<FinalConfirmationPage> {
  bool _isLoading = false;
  String _getFormattedLocation(String? buildingKey, String? floorKey) {
    if (buildingKey == null || buildingKey == 'null') return '-';
    
    String buildingName = '';
    switch (buildingKey) {
      case 'main': buildingName = context.l10n.building_main; break;
      case 'tam': buildingName = context.l10n.building_tam; break;
      case 'hyeong': buildingName = context.l10n.building_hyeong; break;
      case 'chang': buildingName = context.l10n.building_chang; break;
      case 'ye': buildingName = context.l10n.building_ye; break;
      case 'gyeon': buildingName = context.l10n.building_gyeon; break;
      case 'jig': buildingName = context.l10n.building_jig; break;
      case 'other': buildingName = context.l10n.building_other; break;
      default: buildingName = buildingKey;
    }

    if (floorKey == null || floorKey == 'null' || floorKey.isEmpty) return buildingName;
    if (floorKey == 'other') return '$buildingName / ${context.l10n.floor_etc}';
    return '$buildingName / $floorKey';
  }

  Future<void> _submitData() async {
    setState(() => _isLoading = true);
    
    try {
      final fields = {
        'title': widget.titleController.text,
        'content': widget.contentController.text,
        'building': widget.building ?? '',
        'floor': widget.floor ?? '',
        'location_desc': widget.locationDesc.text,
        'pin_x': widget.pinOffset?.dx.toString() ?? '',
        'pin_y': widget.pinOffset?.dy.toString() ?? '',
      };

      final result = await fetchMultipart(
        context: context,
        path: '/main/register/register',
        fields: fields,
        images: widget.images as List<XFile>,
      );

      if (!mounted) return;

      if (result['success']) {
        AppSnackBar.showSuccess(context, context.l10n.finalConfirmSuccess);
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        throw (result['message'] ?? 'Unknown Error');
      }
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, 'Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.myColors;

    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppVal.p_md),
            child: Center(child: AppTextTheme.pageTitle(context, context.l10n.finalConfirmTitle)),
          ),

          Card(
            elevation: 0,
            color: colors.bgMain,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Column(
              children: [
                _buildInfoTile(
                  context, 
                  Icons.assignment_outlined, 
                  context.l10n.finalConfirmLabelTitle, 
                  widget.titleController.text
                ),
                const Divider(height: 1),
                _buildInfoTile(
                  context, 
                  Icons.location_on_outlined, 
                  context.l10n.finalConfirmLabelLocation, 
                  _getFormattedLocation(widget.building, widget.floor)
                ),
                const Divider(height: 1),
                _buildInfoTile(
                  context, 
                  Icons.image_outlined, 
                  context.l10n.finalConfirmLabelPhoto, 
                  context.l10n.finalConfirmPhotoCount(widget.images.length.toString())
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: AppButtonTheme.primaryBtn(context),
                onPressed: _isLoading ? null : _submitData,
                child: _isLoading 
                  ? const SizedBox(
                      width: 24, 
                      height: 24, 
                      child: CircularProgressIndicator(
                        color: Colors.white, 
                        strokeWidth: 3,
                      ),
                    )
                  : Text(context.l10n.finalConfirmSubmit),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildInfoTile(BuildContext context, IconData icon, String title, String displayTrailing) {
    final colors = context.myColors;

    return ListTile(
      leading: Icon(icon, color: colors.secondary, size: 20),
      title: Text(title, style: TextStyle(fontSize: 14, color: colors.textMuted)),
      trailing: SizedBox(
        width: 180,
        child: Text(
          displayTrailing,
          textAlign: TextAlign.end,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}