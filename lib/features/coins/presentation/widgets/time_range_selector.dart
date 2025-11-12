import 'package:flutter/material.dart';
import '../../../../core/app_theme.dart';
import '../../../../core/constants/app_constants.dart';

class TimeRangeSelector extends StatelessWidget {
  final int selectedDays;
  final Function(int) onChanged;

  const TimeRangeSelector({
    super.key,
    required this.selectedDays,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: AppConstants.chartTimeRanges.entries.map((entry) {
          final isSelected = entry.value == selectedDays;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(entry.key),
              selected: isSelected,
              onSelected: (_) => onChanged(entry.value),
              backgroundColor: AppTheme.surfaceColor,
              selectedColor: AppTheme.primaryColor,
              labelStyle: TextStyle(
                color: isSelected
                    ? Colors.white
                    : AppTheme.textSecondaryColor,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}