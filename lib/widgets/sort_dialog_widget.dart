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
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(
        'Sıralama Ölçütü',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sıralama seçenekleri
          ...TaskSortHelper.getAllSortOptions()
              .map((option) => _buildSortOption(option))
              .toList(),

          SizedBox(height: 20),

          // Sıralama yönü başlığı
          Row(
            children: [
              Expanded(
                child: Text(
                  'Sıralama Yönü:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(width: 10),
              _buildDirectionOption(false, 'Artan'),

              _buildDirectionOption(true, 'Azalan'),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('İptal', style: TextStyle(color: Colors.white)),
        ),
        TextButton(
          onPressed: () {
            widget.onSortChanged(_selectedSortOption, _isDescending);
            Navigator.of(context).pop();
          },
          child: Text(
            'Tamam',
            style: TextStyle(
              color: widget.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSortOption(TaskSortOption option) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedSortOption = option;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          children: [
            Icon(
              _selectedSortOption == option
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: Colors.grey.shade900,
              size: 1,
            ),
            SizedBox(width: 16),
            Icon(
              TaskSortHelper.getSortOptionIcon(option),
              size: 20,
              color: widget.primaryColor,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                TaskSortHelper.getSortOptionDescription(option),
                style: TextStyle(
                  fontSize: 16,
                  color: _selectedSortOption == option
                      ? widget.primaryColor
                      : Colors.white,
                  fontWeight: _selectedSortOption == option
                      ? FontWeight.w500
                      : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDirectionOption(bool isDescending, String label) {
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _isDescending = isDescending;
          });
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Row(
            children: [
              Icon(
                _isDescending == isDescending
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: widget.primaryColor,
                size: 20,
              ),
              SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: _isDescending == isDescending
                        ? widget.primaryColor
                        : Colors.white,
                    fontWeight: _isDescending == isDescending
                        ? FontWeight.w500
                        : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
