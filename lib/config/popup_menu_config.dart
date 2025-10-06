import 'package:flutter/material.dart';

class PopupMenuConfig {
  static const Map<String, Map<String, dynamic>> _menuItems = {
    'gunum': {
      'items': [
        {
          'value': 'sirala',
          'label': 'Sıralama ölçütü',
          'icon': Icons.format_line_spacing_outlined,
        },

        {'value': 'tema', 'label': 'Temayı Değiştir', 'icon': Icons.palette},
        {'value': 'gonder', 'label': 'Kopya gönder', 'icon': Icons.share},
        {
          'value': 'yazdir',
          'label': 'Listeyi Yazdır',
          'icon': Icons.print_outlined,
        },
      ],
      'iconColor': Colors.white,
    },
    'onemli': {
      'items': [
        {
          'value': 'sirala',
          'label': 'Sıralama ölçütü',
          'icon': Icons.format_line_spacing_outlined,
        },

        {'value': 'tema', 'label': 'Temayı Değiştir', 'icon': Icons.palette},

        {'value': 'gonder', 'label': 'Kopya gönder', 'icon': Icons.share},
        {
          'value': 'yazdir',
          'label': 'Listeyi Yazdır',
          'icon': Icons.print_outlined,
        },
      ],
      'iconColor': Colors.pinkAccent,
    },
    'planlanan': {
      'items': [
        {
          'value': 'sirala',
          'label': 'Sıralama ölçütü',
          'icon': Icons.format_line_spacing_outlined,
        },

        {'value': 'tema', 'label': 'Temayı Değiştir', 'icon': Icons.palette},

        {'value': 'gonder', 'label': 'Kopya gönder', 'icon': Icons.share},
        {
          'value': 'yazdir',
          'label': 'Listeyi Yazdır',
          'icon': Icons.print_outlined,
        },
      ],
      'iconColor': Colors.tealAccent,
    },

    'gorevler': {
      'items': [
        {
          'value': 'sirala',
          'label': 'Sıralama ölçütü',
          'icon': Icons.format_line_spacing_outlined,
        },

        {'value': 'tema', 'label': 'Temayı Değiştir', 'icon': Icons.palette},

        {'value': 'gonder', 'label': 'Kopya gönder', 'icon': Icons.share},

        {
          'value': 'yazdir',
          'label': 'Listeyi Yazdır',
          'icon': Icons.print_outlined,
        },
      ],
      'iconColor': Colors.indigoAccent,
    },
  };

  static List<PopupMenuItem<String>> getItemsFor(String pageName) {
    final items = _menuItems[pageName]?['items'] as List<dynamic>? ?? [];

    return items.map<PopupMenuItem<String>>((dynamic item) {
      final mapItem = item as Map<String, dynamic>;
      return PopupMenuItem<String>(
        value: mapItem['value'] as String,
        child: Row(
          children: [
            Icon(mapItem['icon'] as IconData, size: 20),
            SizedBox(width: 8),
            Text(mapItem['label'] as String),
          ],
        ),
      );
    }).toList();
  }

  static Color? getIconColorFor(String pageName) {
    return _menuItems[pageName]?['iconColor'] as Color?;
  }
}
