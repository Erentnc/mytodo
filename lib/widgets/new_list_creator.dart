import 'dart:io';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mytodo/models/todo_list_model.dart';
import 'package:mytodo/theme/app_colors.dart';

class NewListCreator extends StatefulWidget {
  final Function(CustomList customList) onListCreated;

  const NewListCreator({super.key, required this.onListCreated});

  @override
  State<NewListCreator> createState() => _NewListCreatorState();
}

class _NewListCreatorState extends State<NewListCreator> {
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _titleController = TextEditingController();

  Color _selectedColor = AppColors.lightPrimary;
  IconData _selectedIcon = Icons.list_alt_rounded;
  String _selectedIconKey = 'list';
  String? _selectedImage;
  File? _customImage;
  final ImagePicker _picker = ImagePicker();

  int _selectedTab = 0; // 0: Renk & İkon, 1: Fotoğraf

  final List<Color> _paletteColors = [
    const Color(0xFF0D9488), // Teal
    const Color(0xFF0284C7), // Sky Blue
    const Color(0xFF4F46E5), // Indigo
    const Color(0xFF7C3AED), // Violet
    const Color(0xFFDB2777), // Pink
    const Color(0xFFE11D48), // Rose
    const Color(0xFFEA580C), // Orange
    const Color(0xFFD97706), // Amber
    const Color(0xFF16A34A), // Green
    const Color(0xFF475569), // Slate
  ];

  final Map<String, IconData> _iconMap = {
    'list': Icons.list_alt_rounded,
    'home': Icons.home_rounded,
    'work': Icons.work_rounded,
    'school': Icons.school_rounded,
    'shopping_cart': Icons.shopping_bag_rounded,
    'favorite': Icons.favorite_rounded,
    'star': Icons.star_rounded,
    'fitness_center': Icons.fitness_center_rounded,
    'local_movies': Icons.movie_rounded,
    'flight': Icons.flight_rounded,
    'cake_rounded': Icons.cake_rounded,
    'music': Icons.music_note_rounded,
    'code': Icons.code_rounded,
    'lock': Icons.lock_rounded,
    'lightbulb': Icons.lightbulb_rounded,
    'fa_gamepad': FontAwesomeIcons.gamepad,
    'fa_book': FontAwesomeIcons.bookOpen,
    'fa_heart': FontAwesomeIcons.heartPulse,
    'fa_car': FontAwesomeIcons.car,
    'fa_camera': FontAwesomeIcons.camera,
  };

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: MediaQuery.of(context).size.width * 0.9,
      constraints: const BoxConstraints(maxHeight: 580),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Canlı Önizleme ve Başlık
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: _selectedColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _selectedColor.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                  child: Icon(_selectedIcon, color: _selectedColor, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Yeni Liste Oluştur',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _titleController.text.trim().isEmpty
                            ? 'Listene bir isim ver'
                            : _titleController.text.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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

            // Liste Başlığı TextField
            TextField(
              controller: _titleController,
              focusNode: _focusNode,
              onChanged: (_) => setState(() {}),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
              decoration: InputDecoration(
                hintText: 'Liste başlığı (ör. Alışveriş, Proje)',
                prefixIcon: Icon(
                  Icons.edit_outlined,
                  color: _selectedColor,
                  size: 20,
                ),
                suffixIcon: _titleController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _titleController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                fillColor: isDark
                    ? const Color(0xFF24242A)
                    : Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: _selectedColor, width: 2),
                ),
              ),
              onSubmitted: (_) => _createList(),
            ),

            const SizedBox(height: 18),

            // Segment Seçici (İkon & Renk vs Fotoğraf)
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF24242A) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  _buildTabButton(0, 'İkon & Renk', Icons.palette_outlined),
                  _buildTabButton(1, 'Arka Plan', Icons.image_outlined),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Tab İçeriği
            if (_selectedTab == 0) ...[
              // Renk Paleti
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _paletteColors.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final color = _paletteColors[index];
                    final isSelected = _selectedColor == color;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = color),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.5),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                size: 20,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // İkon Izgarası
              SizedBox(
                height: 110,
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemCount: _iconMap.length,
                  itemBuilder: (context, index) {
                    final key = _iconMap.keys.elementAt(index);
                    final icon = _iconMap[key]!;
                    final isSelected = _selectedIconKey == key;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedIconKey = key;
                          _selectedIcon = icon;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? _selectedColor.withValues(alpha: 0.2)
                              : (isDark
                                    ? const Color(0xFF24242A)
                                    : Colors.grey.shade100),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? _selectedColor
                                : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          icon,
                          color: isSelected
                              ? _selectedColor
                              : (isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade700),
                          size: 22,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ] else ...[
              // Arka Plan Fotoğraf Seçimi
              SizedBox(
                height: 166,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: GridView.builder(
                        physics: const BouncingScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              childAspectRatio: 1.4,
                            ),
                        itemCount: _availableImages.length,
                        itemBuilder: (context, index) {
                          final img = _availableImages[index];
                          final isSelected =
                              _selectedImage == img && _customImage == null;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedImage = img;
                                _customImage = null;
                              });
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(img, fit: BoxFit.cover),
                                  if (isSelected)
                                    Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: _selectedColor,
                                          width: 3,
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                        color: Colors.black.withValues(
                                          alpha: 0.3,
                                        ),
                                      ),
                                      child: Center(
                                        child: Icon(
                                          Icons.check_circle_rounded,
                                          color: _selectedColor,
                                          size: 26,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: _pickCustomImage,
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: _selectedColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          icon: Icon(
                            Icons.add_photo_alternate_rounded,
                            size: 18,
                            color: _selectedColor,
                          ),
                          label: Text(
                            _customImage != null
                                ? 'Özel Görsel Seçildi'
                                : 'Galeriden Seç',
                            style: TextStyle(
                              color: _selectedColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (_selectedImage != null || _customImage != null)
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _selectedImage = null;
                                _customImage = null;
                              });
                            },
                            child: const Text(
                              'Kaldır',
                              style: TextStyle(color: Colors.red, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Aksiyon Butonları
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'İptal',
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _createList,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Liste Oluştur',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(int index, String label, IconData icon) {
    final isSelected = _selectedTab == index;
    final theme = Theme.of(context);

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? theme.colorScheme.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected
                    ? _selectedColor
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected
                      ? _selectedColor
                      : theme.colorScheme.onSurfaceVariant,
                ),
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

  void _createList() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen liste başlığı girin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    String? backgroundImage;
    if (_customImage != null) {
      backgroundImage = _customImage!.path;
    } else if (_selectedImage != null) {
      backgroundImage = _selectedImage;
    }

    final customList = CustomList(
      title: title,
      iconKey: _selectedIconKey,
      color: _selectedColor,
      backgroundImage: backgroundImage,
    );

    widget.onListCreated(customList);
    Navigator.pop(context);
  }
}
