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
      colorValue: data['colorValue'] ?? Colors.blue.value,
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
      colorValue: list.color.value,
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

  static IconData _getIconFromKey(String iconKey) {
    final iconMap = <String, IconData>{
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

    return iconMap[iconKey] ?? Icons.list;
  }

  static String getKeyFromIcon(IconData icon) {
    final iconMap = <String, IconData>{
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

    for (String key in iconMap.keys) {
      if (iconMap[key] == icon) {
        return key;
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
