import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/theme/values.dart';
import 'package:pingo/theme/components/index.dart';
import 'package:pingo/widgets/snack_bar.dart';
import 'package:pingo/main.dart';

class PhotoUploader extends StatelessWidget {
  final List<XFile> images;
  final Function(List<XFile>) onChanged;

  PhotoUploader({
    super.key,
    required this.images,
    required this.onChanged,
  });

  final ImagePicker _picker = ImagePicker();
  final int _maxImages = 4;

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    if (images.length >= _maxImages) {
      AppSnackBar.showInfo(context, context.l10n.photoMaxError(_maxImages.toString()));
      return;
    }

    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 40,
        maxWidth: 1000,
      );

      if (pickedFile != null) {
        onChanged([...images, pickedFile]);
      }
    } catch (e) {
      debugPrint('이미지 선택 중 오류 발생: $e');
      if (context.mounted) {
        AppSnackBar.showError(context, context.l10n.photoPermissionError);
      }
    }
  }

  void _removeImage(int index) {
    List<XFile> newList = List.from(images);
    newList.removeAt(index);
    onChanged(newList);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.myColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppVal.p_md),
          child: Center(child: AppTextTheme.pageTitle(context, context.l10n.photoTitle)),
        ),
        const SizedBox(height: 40),

        // ======================================================== 버튼

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              style: AppButtonTheme.subBtn(context),
              onPressed: () => _pickImage(context, ImageSource.camera),
              icon: const Icon(Icons.camera_alt),
              label: Text(context.l10n.photoSourceCamera),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              style: AppButtonTheme.subBtn(context),
              onPressed: () => _pickImage(context, ImageSource.gallery),
              icon: const Icon(Icons.photo_library),
              label: Text(context.l10n.photoSourceGallery),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // ======================================================== 그리드

        images.isEmpty
            ? Padding(padding: EdgeInsets.symmetric(vertical: 50), child: Text(context.l10n.photoNoSelection))
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: images.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 1,
                  ),
                  itemBuilder: (context, index) {
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: double.infinity,
                              height: double.infinity,
                              child: Image.file(
                                File(images[index].path),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        // ======================================== 삭제 버튼
                        Positioned(
                          right: -5,
                          top: -5,
                          child: GestureDetector(
                            onTap: () => _removeImage(index),
                            child: CircleAvatar(
                              radius: 12,
                              backgroundColor: colors.bgSub,
                              child: const Icon(Icons.close, size: 16, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

        const SizedBox(height: 8),
        Text(
          '${images.length} / $_maxImages',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}