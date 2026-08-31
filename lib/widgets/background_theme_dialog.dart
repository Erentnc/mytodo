import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: theme.colorScheme.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Başlık
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: widget.primaryColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.wallpaper_rounded,
                      color: widget.primaryColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Arka Plan Teması',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          'Sayfanız için bir tema seçin',
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Duvar Kağıtları Izgarası
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _availableImages.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.25,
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
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? widget.primaryColor
                              : (isDark
                                  ? Colors.grey.shade800
                                  : Colors.grey.shade300),
                          width: isSelected ? 3 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: widget.primaryColor.withValues(alpha: 0.35),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ]
                            : null,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(imagePath, fit: BoxFit.cover),
                            if (isSelected)
                              Container(
                                color: Colors.black.withValues(alpha: 0.25),
                                child: Center(
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    color: widget.primaryColor,
                                    size: 26,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // Özel Fotoğraf Seçim Kartı
              GestureDetector(
                onTap: _pickCustomImage,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: _customImage != null
                        ? widget.primaryColor.withValues(alpha: 0.12)
                        : (isDark
                            ? const Color(0xFF24242A)
                            : Colors.grey.shade100),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _customImage != null
                          ? widget.primaryColor
                          : (isDark
                              ? Colors.grey.shade800
                              : Colors.grey.shade300),
                      width: _customImage != null ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.add_photo_alternate_rounded,
                        color: _customImage != null
                            ? widget.primaryColor
                            : theme.colorScheme.onSurfaceVariant,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _customImage != null
                              ? 'Galeriden fotoğraf seçildi'
                              : 'Galeriden Kendi Fotoğrafını Yükle',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: _customImage != null
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: _customImage != null
                                ? widget.primaryColor
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      if (_customImage != null)
                        Icon(
                          Icons.check_circle_rounded,
                          color: widget.primaryColor,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Alt Butonlar
              Row(
                children: [
                  if (_selectedImage != null || _customImage != null)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedImage = null;
                          _customImage = null;
                        });
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text('Kaldır'),
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'İptal',
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _applyTheme,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Uygula',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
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
      debugPrint('Fotoğraf seçilirken hata oluştu: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Fotoğraf seçilirken bir hata oluştu'),
            backgroundColor: Colors.red,
          ),
        );
      }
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
