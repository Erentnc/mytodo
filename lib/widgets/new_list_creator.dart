// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mytodo/models/todo_list_model.dart'; // CustomList için import ekledik
import 'dart:io';

class NewListCreator extends StatefulWidget {
  final Function(CustomList customList) onListCreated;

  const NewListCreator({super.key, required this.onListCreated});

  @override
  State<NewListCreator> createState() => _NewListCreatorState();
}

class _NewListCreatorState extends State<NewListCreator> {
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _titleController = TextEditingController();
  Color _selectedColor = Colors.teal;
  IconData _selectedIcon = Icons.add_reaction_outlined;
  String? _selectedImage;
  File? _customImage; // Galerideki özel fotoğraf için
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

  // İkon veri yapısı - her ikonun unique identifier'ı için
  final Map<String, IconData> _iconMap = {
    'list': Icons.list,
    'home': Icons.home,
    'work': Icons.work,
    'school': Icons.school,
    'shopping_cart': Icons.shopping_cart,
    'favorite': Icons.favorite,
    'star': Icons.star,
    'directions_run': Icons.directions_run,
    'fitness_center': Icons.fitness_center,
    'local_movies': Icons.local_movies,
    'beach_access': Icons.beach_access,
    'card_giftcard': Icons.card_giftcard,
    'flight': Icons.flight,
    'cake_rounded': Icons.cake_rounded,
    'access_alarms_sharp': Icons.access_alarms_sharp,
    'anchor_outlined': Icons.anchor_outlined,
    'apartment_outlined': Icons.apartment_outlined,
    'fa_venus_mars': FontAwesomeIcons.venusMars,
    'fa_moon': FontAwesomeIcons.moon,
    'fa_euro_sign': FontAwesomeIcons.euroSign,
    'fa_desktop': FontAwesomeIcons.desktop,
    'fa_music': FontAwesomeIcons.music,
    'fa_gamepad': FontAwesomeIcons.gamepad,
    'fa_file': FontAwesomeIcons.file,
    'fa_rocket': FontAwesomeIcons.rocket,
    'fa_apple_alt': FontAwesomeIcons.appleAlt,
    'fa_credit_card': FontAwesomeIcons.creditCard,
    'fa_code': FontAwesomeIcons.code,
    'fa_lock': FontAwesomeIcons.lock,
    'fa_map': FontAwesomeIcons.map,
  };

  String _selectedIconKey = 'add_reaction_outlined';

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
    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      padding: EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Yeni Liste',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 20),

          Row(
            children: [
              GestureDetector(
                onTap: () => _showIconSelector(context),
                child: Icon(_selectedIcon, color: _selectedColor, size: 28),
              ),
              SizedBox(width: 15),
              Expanded(
                child: TextField(
                  controller: _titleController,
                  focusNode: _focusNode,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Liste başlığı girin',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey[600]!),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: _selectedColor, width: 2),
                    ),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 25),

          // Seçenek butonları
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildOptionButton('Renk', () => _showColorSelector(context)),
              _buildOptionButton('Fotoğraf', () => _showImageSelector(context)),
              _buildOptionButton('Özel', () => _pickCustomImage()),
            ],
          ),

          SizedBox(height: 30),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'İPTAL',
                  style: TextStyle(
                    color: Colors.grey[300],
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              SizedBox(width: 15),
              ElevatedButton(
                onPressed: _createList,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'LİSTE OLUŞTUR',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: _selectedColor, width: 1.5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                color: _selectedColor,
                fontWeight: FontWeight.w500,
                fontSize: 13,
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

  void _createList() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lütfen liste başlığı girin'),
          backgroundColor: Colors.red[400],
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
      title: _titleController.text.trim(),
      iconKey: _selectedIconKey,
      color: _selectedColor,
      backgroundImage: backgroundImage,
    );

    widget.onListCreated(customList);
    Navigator.pop(context);
  }

  void _showColorSelector(BuildContext context) {
    final List<Color> colors = [
      Colors.red,
      Colors.pink,
      Colors.purple,
      Colors.deepPurple,
      Colors.indigo,
      Colors.blue,
      Colors.lightBlue,
      Colors.cyan,
      Colors.teal,
      Colors.green,
      Colors.lightGreen,
      Colors.lime,
      Colors.yellow,
      Colors.amber,
      Colors.orange,
      Colors.deepOrange,
      Colors.brown,
      Colors.grey,
      Colors.blueGrey,
      Colors.white,
    ];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Renk Seçin',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.grey[850],
          content: SizedBox(
            width: double.maxFinite,
            child: GridView.builder(
              shrinkWrap: true,
              itemCount: colors.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedColor = colors[index];
                    });
                    Navigator.pop(context);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors[index],
                      shape: BoxShape.circle,
                      border: _selectedColor == colors[index]
                          ? Border.all(color: Colors.white, width: 3)
                          : null,
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showIconSelector(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'İkon Seçin',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.grey[850],
          content: SizedBox(
            width: double.maxFinite,
            child: GridView.builder(
              shrinkWrap: true,
              itemCount: _iconMap.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                String iconKey = _iconMap.keys.elementAt(index);
                IconData iconData = _iconMap[iconKey]!;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedIconKey = iconKey;
                      _selectedIcon = iconData;
                      _selectedImage = null;
                    });
                    Navigator.pop(context);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: _selectedIconKey == iconKey
                          ? _selectedColor.withOpacity(0.3)
                          : Colors.grey.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: _selectedIconKey == iconKey
                          ? Border.all(color: _selectedColor, width: 2)
                          : null,
                    ),
                    child: Icon(
                      iconData,
                      color: _selectedIconKey == iconKey
                          ? _selectedColor
                          : Colors.grey[400],
                      size: 24,
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showImageSelector(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Fotoğraf Seçin',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.grey[850],
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: GridView.builder(
              shrinkWrap: true,
              itemCount: _availableImages.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedImage = _availableImages[index];
                      _customImage = null;
                    });
                    Navigator.pop(context);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: _selectedImage == _availableImages[index]
                          ? Border.all(color: _selectedColor, width: 3)
                          : Border.all(color: Colors.grey[600]!, width: 1),
                      image: DecorationImage(
                        image: AssetImage(_availableImages[index]),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedImage = null;
                });
                Navigator.pop(context);
              },
              child: Text(
                'Fotoğrafı Kaldır',
                style: TextStyle(color: Colors.red[300]),
              ),
            ),
          ],
        );
      },
    );
  }
}
