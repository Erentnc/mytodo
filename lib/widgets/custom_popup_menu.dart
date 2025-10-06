import 'package:flutter/material.dart';
import '../config/popup_menu_config.dart';

class CustomPopupMenu extends StatelessWidget {
  final String pageName;
  final Function(String) onSelected;

  const CustomPopupMenu({
    super.key,
    required this.pageName,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(
        Icons.more_vert,
        size: 28,
        color: PopupMenuConfig.getIconColorFor(pageName),
      ),
      itemBuilder: (context) => PopupMenuConfig.getItemsFor(pageName),
      onSelected: onSelected,
    );
  }
}