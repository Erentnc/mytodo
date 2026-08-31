// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class TodoListModel {
  final String id;
  final String title;
  final String iconKey;
  final int colorValue;
  final bool isDefault;
  final String? backgroundImage;
  final String userId;

  TodoListModel({
    required this.id,
    required this.title,
    required this.iconKey,
    required this.colorValue,
    this.isDefault = false,
    this.backgroundImage,
    required this.userId,
  });

  IconData get icon => _getIconFromKey(iconKey);

  Color get color => Color(colorValue);

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'title': title,
      'iconKey': iconKey,
      'colorValue': colorValue,
      'isDefault': isDefault,
      'backgroundImage': backgroundImage,
      'userId': userId,
    };
  }

  factory TodoListModel.fromFirestore(
    Map<String, dynamic> data,
    String documentId,
  ) {
    return TodoListModel(
      id: documentId,
      title: data['title'] ?? '',
      iconKey: data['iconKey'] ?? 'list',
      colorValue: data['colorValue'] ?? Colors.blue.toARGB32(),
      isDefault: data['isDefault'] ?? false,
      backgroundImage: data['backgroundImage'],
      userId: data['userId'] ?? '',
    );
  }

  factory TodoListModel.fromCustomList(
    CustomList list,
    String id,
    String userId,
  ) {
    return TodoListModel(
      id: id,
      title: list.title,
      iconKey: list.iconKey,
      colorValue: list.color.toARGB32(),
      backgroundImage: list.backgroundImage,
      userId: userId,
    );
  }

  CustomList toCustomList() {
    return CustomList(
      title: title,
      iconKey: iconKey,
      color: color,
      backgroundImage: backgroundImage,
    );
  }

  TodoListModel copyWith({
    String? id,
    String? title,
    String? iconKey,
    int? colorValue,
    bool? isDefault,
    String? backgroundImage,
    String? userId,
  }) {
    return TodoListModel(
      id: id ?? this.id,
      title: title ?? this.title,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      isDefault: isDefault ?? this.isDefault,
      backgroundImage: backgroundImage ?? this.backgroundImage,
      userId: userId ?? this.userId,
    );
  }

  // Uygulama genelinde kullanılan tüm ikonların anahtar-değer eşleşmesi
  static const Map<String, IconData> availableIcons = {
    'list': Icons.list_alt_rounded,
    'home': Icons.home_rounded,
    'work': Icons.work_rounded,
    'school': Icons.school_rounded,
    'shopping_cart': Icons.shopping_bag_rounded,
    'favorite': Icons.favorite_rounded,
    'star': Icons.star_rounded,
    'fitness_center': Icons.fitness_center_rounded,
    'local_movies': Icons.movie_rounded,
    'beach_access': Icons.beach_access_rounded,
    'card_giftcard': Icons.card_giftcard_rounded,
    'flight': Icons.flight_rounded,
    'cake_rounded': Icons.cake_rounded,
    'music': Icons.music_note_rounded,
    'code': Icons.code_rounded,
    'lock': Icons.lock_rounded,
    'lightbulb': Icons.lightbulb_rounded,
    'directions_run': Icons.directions_run_rounded,
    'access_alarms_sharp': Icons.alarm_rounded,
    'anchor_outlined': Icons.anchor_rounded,
    'apartment_outlined': Icons.apartment_rounded,
    'fa_gamepad': FontAwesomeIcons.gamepad,
    'fa_book': FontAwesomeIcons.bookOpen,
    'fa_heart': FontAwesomeIcons.heartPulse,
    'fa_car': FontAwesomeIcons.car,
    'fa_camera': FontAwesomeIcons.camera,
    'fa_desktop': FontAwesomeIcons.desktop,
    'fa_music': FontAwesomeIcons.music,
    'fa_file': FontAwesomeIcons.file,
    'fa_rocket': FontAwesomeIcons.rocket,
    'fa_credit_card': FontAwesomeIcons.creditCard,
    'fa_code': FontAwesomeIcons.code,
    'fa_lock': FontAwesomeIcons.lock,
    'fa_map': FontAwesomeIcons.map,
    'fa_moon': FontAwesomeIcons.moon,
    'fa_euro_sign': FontAwesomeIcons.euroSign,
    'fa_venus_mars': FontAwesomeIcons.venusMars,
  };

  static IconData _getIconFromKey(String iconKey) {
    if (availableIcons.containsKey(iconKey)) {
      return availableIcons[iconKey]!;
    }

    // Sayısal codePoint olarak kaydedilmiş eski kayıtlar için destek
    final codePoint = int.tryParse(iconKey);
    if (codePoint != null) {
      for (final icon in availableIcons.values) {
        if (icon.codePoint == codePoint) {
          return icon;
        }
      }
    }

    // Eski/Alternatif anahtarlar için geriye dönük uyumluluk
    switch (iconKey.toLowerCase()) {
      case 'list':
        return Icons.list_alt_rounded;
      case 'home':
        return Icons.home_rounded;
      case 'work':
        return Icons.work_rounded;
      case 'school':
        return Icons.school_rounded;
      case 'shopping_cart':
      case 'shopping_bag':
        return Icons.shopping_bag_rounded;
      case 'favorite':
      case 'heart':
        return Icons.favorite_rounded;
      case 'star':
        return Icons.star_rounded;
      case 'fitness_center':
      case 'gym':
        return Icons.fitness_center_rounded;
      case 'local_movies':
      case 'movie':
        return Icons.movie_rounded;
      case 'flight':
      case 'plane':
        return Icons.flight_rounded;
      case 'cake_rounded':
      case 'cake':
        return Icons.cake_rounded;
      case 'music':
      case 'fa_music':
        return Icons.music_note_rounded;
      case 'code':
      case 'fa_code':
        return Icons.code_rounded;
      case 'lock':
      case 'fa_lock':
        return Icons.lock_rounded;
      case 'lightbulb':
        return Icons.lightbulb_rounded;
      case 'fa_book':
        return FontAwesomeIcons.bookOpen;
      case 'fa_heart':
        return FontAwesomeIcons.heartPulse;
      case 'fa_car':
        return FontAwesomeIcons.car;
      case 'fa_camera':
        return FontAwesomeIcons.camera;
      case 'fa_gamepad':
        return FontAwesomeIcons.gamepad;
      default:
        return Icons.list_alt_rounded;
    }
  }

  static String getKeyFromIcon(IconData icon) {
    for (final entry in availableIcons.entries) {
      if (entry.value == icon ||
          (entry.value.codePoint == icon.codePoint &&
              entry.value.fontFamily == icon.fontFamily)) {
        return entry.key;
      }
    }
    return 'list';
  }
}

class CustomList {
  final String title;
  final String iconKey;
  final Color color;
  final String? backgroundImage;

  CustomList({
    required this.title,
    required this.iconKey,
    required this.color,
    this.backgroundImage,
  });

  IconData get icon => TodoListModel._getIconFromKey(iconKey);

  CustomList.fromIcon({
    required this.title,
    required IconData icon,
    required this.color,
    this.backgroundImage,
  }) : iconKey = TodoListModel.getKeyFromIcon(icon);
}
