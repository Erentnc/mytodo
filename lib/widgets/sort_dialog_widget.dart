import 'package:flutter/material.dart';
import '../helpers/task_sort_helper.dart';

class SortDialogWidget extends StatefulWidget {
  final TaskSortOption currentSortOption;
  final bool isDescending;
  final Color primaryColor;
  final Function(TaskSortOption, bool) onSortChanged;

  const SortDialogWidget({
    super.key,
    required this.currentSortOption,
    required this.isDescending,
    required this.primaryColor,
    required this.onSortChanged,
  });

  static void show({
    required BuildContext context,
    required TaskSortOption currentSortOption,
    required bool isDescending,
    required Color primaryColor,
    required Function(TaskSortOption, bool) onSortChanged,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SortDialogWidget(
          currentSortOption: currentSortOption,
          isDescending: isDescending,
          primaryColor: primaryColor,
          onSortChanged: onSortChanged,
        );
      },
    );
  }

  @override
  State<SortDialogWidget> createState() => _SortDialogWidgetState();
}

class _SortDialogWidgetState extends State<SortDialogWidget> {
  late TaskSortOption _selectedSortOption;
  late bool _isDescending;

  @override
  void initState() {
    super.initState();
    _selectedSortOption = widget.currentSortOption;
    _isDescending = widget.isDescending;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: theme.colorScheme.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Başlık
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: widget.primaryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.sort_rounded,
                    color: widget.primaryColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  'Sıralama Ölçütü',
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Sıralama Seçenekleri
            ...TaskSortHelper.getAllSortOptions().map(
              (option) => _buildSortOption(option, isDark),
            ),

            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 14),

            // Sıralama Yönü (Segmented Pill Seçici)
            Row(
              children: [
                Text(
                  'Yön:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF24242A)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _buildDirectionPill(false, 'Artan (A-Z)', Icons.arrow_upward_rounded),
                        _buildDirectionPill(true, 'Azalan (Z-A)', Icons.arrow_downward_rounded),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Aksiyon Butonları
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'İptal',
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      widget.onSortChanged(_selectedSortOption, _isDescending);
                      Navigator.of(context).pop();
                    },
                    child: const Text(
                      'Uygula',
                      style: TextStyle(fontWeight: FontWeight.bold),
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

  Widget _buildSortOption(TaskSortOption option, bool isDark) {
    final isSelected = _selectedSortOption == option;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedSortOption = option;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? widget.primaryColor.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? widget.primaryColor.withValues(alpha: 0.5)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                TaskSortHelper.getSortOptionIcon(option),
                size: 20,
                color: isSelected
                    ? widget.primaryColor
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  TaskSortHelper.getSortOptionDescription(option),
                  style: TextStyle(
                    fontSize: 15,
                    color: isSelected
                        ? widget.primaryColor
                        : theme.colorScheme.onSurface,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle_rounded,
                  size: 20,
                  color: widget.primaryColor,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDirectionPill(bool isDesc, String label, IconData icon) {
    final isSelected = _isDescending == isDesc;
    final theme = Theme.of(context);

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _isDescending = isDesc;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.surface
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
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
                size: 14,
                color: isSelected
                    ? widget.primaryColor
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected
                      ? widget.primaryColor
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
