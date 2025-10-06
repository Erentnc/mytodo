// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class BackgroundThemeDialog extends StatefulWidget {
  final String currentBackgroundImage;
  final Function(String?) onBackgroundChanged;
  final Color primaryColor;

  const BackgroundThemeDialog({
    super.key,
    required this.currentBackgroundImage,
    required this.onBackgroundChanged,
    required this.primaryColor,
  });

  @override
  State<BackgroundThemeDialog> createState() => _BackgroundThemeDialogState();

  static void show({
    required BuildContext context,
    required String currentBackgroundImage,
    required Function(String?) onBackgroundChanged,
    required Color primaryColor,
  }) {
    showDialog(
      context: context,
      builder: (context) => BackgroundThemeDialog(
        currentBackgroundImage: currentBackgroundImage,
        onBackgroundChanged: onBackgroundChanged,
        primaryColor: primaryColor,
      ),
    );
  }
}

class _BackgroundThemeDialogState extends State<BackgroundThemeDialog> {
  String? _selectedImage;
  File? _customImage;
  final ImagePicker _picker = ImagePicker();

  final List<String> _availableImages = [
    'assets/images/anitkabir.jpg',
    'assets/images/ant.jpg',
    'assets/images/kapadokya.jpg',
    'assets/images/kizkulesi.jpg',
    'assets/images/kopru.jpg',
    'assets/images/tanri.jpg',
    'assets/images/pamukkale.jpg',
    'assets/images/sumela.jpg',
    'assets/images/yedigoller.jpg',
  ];

  @override
  void initState() {
    super.initState();
    _selectedImage = widget.currentBackgroundImage;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Tema Seçin',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),

      backgroundColor: Colors.grey[850],
      contentPadding: EdgeInsets.all(20),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Fotoğraf',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: _availableImages.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.2,
                ),
                itemBuilder: (context, index) {
                  final imagePath = _availableImages[index];
                  final isSelected =
                      _selectedImage == imagePath && _customImage == null;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedImage = imagePath;
                        _customImage = null;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? widget.primaryColor
                              : Colors.grey[600]!,
                          width: isSelected ? 3 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: widget.primaryColor.withOpacity(0.3),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                              ]
                            : null,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.asset(imagePath, fit: BoxFit.cover),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 20),
              Text(
                'Özel Tema',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 5),

              _buildCustomImageButton(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            setState(() {
              _selectedImage = null;
              _customImage = null;
            });
          },
          child: Text(
            'Temayı Kaldır',
            style: TextStyle(color: Colors.red[300]),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'İPTAL',
            style: TextStyle(
              color: Colors.grey[300],
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: _applyTheme,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            'UYGULA',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: widget.primaryColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomImageButton() {
    final isCustomSelected = _customImage != null;

    return GestureDetector(
      onTap: _pickCustomImage,
      child: Container(
        height: 72,
        width: 92,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isCustomSelected ? widget.primaryColor : Colors.grey[600]!,
            width: isCustomSelected ? 3 : 1.5,
          ),
          color: Colors.transparent,
          boxShadow: isCustomSelected
              ? [
                  BoxShadow(
                    color: widget.primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              color: isCustomSelected ? widget.primaryColor : Colors.grey[400],
              size: 28,
            ),
            SizedBox(width: 8),
            Text(
              _customImage != null ? 'Özel' : 'Özel',
              style: TextStyle(
                color: isCustomSelected
                    ? widget.primaryColor
                    : Colors.grey[400],
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickCustomImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _customImage = File(image.path);
          _selectedImage = null;
        });
      }
    } catch (e) {
      print('Fotoğraf seçilirken hata oluştu: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fotoğraf seçilirken bir hata oluştu'),
          backgroundColor: Colors.red[400],
        ),
      );
    }
  }

  void _applyTheme() {
    String? finalBackgroundImage;

    if (_customImage != null) {
      finalBackgroundImage = _customImage!.path;
    } else if (_selectedImage != null) {
      finalBackgroundImage = _selectedImage;
    }

    widget.onBackgroundChanged(finalBackgroundImage);
    Navigator.pop(context);
  }
}
