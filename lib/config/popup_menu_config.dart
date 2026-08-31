import 'package:flutter/material.dart';
import 'package:mytodo/theme/app_colors.dart';

class PopupMenuConfig {
  static const Map<String, Map<String, dynamic>> _menuItems = {
    'gunum': {
      'items': [
        {
          'value': 'sirala',
          'label': 'Sıralama ölçütü',
          'icon': Icons.format_line_spacing_outlined,
        },
        {'value': 'tema', 'label': 'Temayı Değiştir', 'icon': Icons.palette_outlined},
        {'value': 'gonder', 'label': 'Kopya gönder', 'icon': Icons.share_outlined},
        {
          'value': 'yazdir',
          'label': 'Listeyi Yazdır',
          'icon': Icons.print_outlined,
        },
      ],
      'iconColor': AppColors.gunumLight,
    },
    'onemli': {
      'items': [
        {
          'value': 'sirala',
          'label': 'Sıralama ölçütü',
          'icon': Icons.format_line_spacing_outlined,
        },
        {'value': 'tema', 'label': 'Temayı Değiştir', 'icon': Icons.palette_outlined},
        {'value': 'gonder', 'label': 'Kopya gönder', 'icon': Icons.share_outlined},
        {
          'value': 'yazdir',
          'label': 'Listeyi Yazdır',
          'icon': Icons.print_outlined,
        },
      ],
      'iconColor': AppColors.onemliLight,
    },
    'planlanan': {
      'items': [
        {
          'value': 'sirala',
          'label': 'Sıralama ölçütü',
          'icon': Icons.format_line_spacing_outlined,
        },
        {'value': 'tema', 'label': 'Temayı Değiştir', 'icon': Icons.palette_outlined},
        {'value': 'gonder', 'label': 'Kopya gönder', 'icon': Icons.share_outlined},
        {
          'value': 'yazdir',
          'label': 'Listeyi Yazdır',
          'icon': Icons.print_outlined,
        },
      ],
      'iconColor': AppColors.planlananLight,
    },
    'gorevler': {
      'items': [
        {
          'value': 'sirala',
          'label': 'Sıralama ölçütü',
          'icon': Icons.format_line_spacing_outlined,
        },
        {'value': 'tema', 'label': 'Temayı Değiştir', 'icon': Icons.palette_outlined},
        {'value': 'gonder', 'label': 'Kopya gönder', 'icon': Icons.share_outlined},
        {
          'value': 'yazdir',
          'label': 'Listeyi Yazdır',
          'icon': Icons.print_outlined,
        },
      ],
      'iconColor': AppColors.gorevlerLight,
    },
  };

  static List<PopupMenuItem<String>> getItemsFor(BuildContext context, String pageName) {
    final items = _menuItems[pageName]?['items'] as List<dynamic>? ?? [];
    final theme = Theme.of(context);
    final itemColor = theme.colorScheme.onSurface;

    return items.map<PopupMenuItem<String>>((dynamic item) {
      final mapItem = item as Map<String, dynamic>;
      return PopupMenuItem<String>(
        value: mapItem['value'] as String,
        child: Row(
          children: [
            Icon(
              mapItem['icon'] as IconData,
              size: 20,
              color: itemColor,
            ),
            const SizedBox(width: 12),
            Text(
              mapItem['label'] as String,
              style: TextStyle(
                color: itemColor,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  static Color getIconColorFor(String pageName) {
    return _menuItems[pageName]?['iconColor'] as Color? ?? Colors.grey;
  }
}
