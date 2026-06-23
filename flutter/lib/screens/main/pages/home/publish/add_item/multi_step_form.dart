import 'package:flutter/material.dart';
import 'package:pingo/main.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/screens/main/pages/home/publish/add_item/pages/index.dart';
import 'package:image_picker/image_picker.dart';

class MultiStepFormPage extends StatefulWidget {
  const MultiStepFormPage({super.key});

  @override
  State<MultiStepFormPage> createState() => _MultiStepFormPageState();
}

class _MultiStepFormPageState extends State<MultiStepFormPage> {
  int _currentPage = 1;
  final int _totalSafePages = 3;

  void _nextPage() {
    if (_currentPage >= 3) {
      setState(() => _currentPage++);
      return;
    }
    if (_formKey.currentState!.validate()) {
      if (_currentPage < _totalSafePages) {
        setState(() => _currentPage++);
      }
    }
}
  void _prevPage() {
    if (_currentPage > 1) {
      setState(() {
        _currentPage--;
      });
    }
  }

  final _formKey = GlobalKey<FormState>();

  // ===================================================
  
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  String? _selectedBuilding = "unknown";
  List<XFile> _images = [];

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  // ===================================================

  @override
  Widget build(BuildContext context) {
    final colors = context.myColors;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.publishLost),
        backgroundColor: colors.bgSub,
        foregroundColor: colors.greyWhite,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: IndexedStack(
                  index: _currentPage - 1,
                  children: [
                    Page1(
                      currentPage: _currentPage,
                      titleController: _titleController,
                      contentController: _contentController,
                      selectedBuilding: _selectedBuilding,
                      onBuildingChanged: (val) {
                        setState(() {
                          _selectedBuilding = val;
                        });
                      },
                    ),
                    PhotoUploader(
                      images: _images,
                      onChanged: (newList) {
                        setState(() {
                          _images = newList;
                        });
                      },
                    ),
                    FinalConfirmationPage(
                      titleController: _titleController,
                      contentController: _contentController,
                      building: _selectedBuilding,
                      images: _images,
                    ),
                  ],
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                // ====================================== 뒤로

                IconButton(
                  onPressed: _currentPage > 1 ? _prevPage : null,
                  icon: _currentPage > 1 
                      ? const Icon(Icons.arrow_back_ios)
                      : const Opacity(opacity: 0, child: Icon(Icons.arrow_back_ios)),
                  color: colors.textMuted,
                  iconSize: 32,
                ),

                // ====================================== 점들

                Row(
                  children: List.generate(_totalSafePages, (index) {
                    int dotIndex = index + 1;
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dotIndex <= _currentPage ? colors.greyWhite : Colors.transparent,
                        border: Border.all(
                          color: colors.greyWhite,
                          width: 1,
                        ),
                      ),
                    );
                  }),
                ),

                // ====================================== 앞으로

                IconButton(
                  onPressed: _currentPage < _totalSafePages ? _nextPage : null,
                  icon: _currentPage < _totalSafePages 
                      ? const Icon(Icons.arrow_forward_ios)
                      : const Opacity(opacity: 0, child: Icon(Icons.arrow_forward_ios)),
                  color: colors.textMuted,
                  iconSize: 32,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}