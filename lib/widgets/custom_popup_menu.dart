import 'package:flutter/material.dart';
import '../config/popup_menu_config.dart';

class CustomPopupMenu extends StatelessWidget {
  final String pageName;
  final Function(String) onSelected;
  final Color? iconColor;

  const CustomPopupMenu({
    super.key,
    required this.pageName,
    required this.onSelected,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PopupMenuButton<String>(
      icon: Icon(
        Icons.more_vert_rounded,
        size: 28,
        color: iconColor ?? PopupMenuConfig.getIconColorFor(pageName),
      ),
      color: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isDark ? const Color(0xFF323238) : Colors.grey.shade200,
          width: 1,
        ),
      ),
      itemBuilder: (ctx) => PopupMenuConfig.getItemsFor(ctx, pageName),
      onSelected: onSelected,
    );
  }
}
