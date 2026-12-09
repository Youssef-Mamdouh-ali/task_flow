import 'package:flutter/material.dart';

import '../../../../core/app_colors.dart';

class CategorySelector extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onChanged;

  const CategorySelector({
    super.key,
    required this.selectedCategory,
    required this.onChanged,
  });

  static const List _categories = [
    {'name': 'Study', 'icon': Icons.menu_book_rounded},
    {'name': 'Work', 'icon': Icons.work_outline_rounded},
    {'name': 'Personal', 'icon': Icons.person_outline_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _categories.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        final name = item['name'] as String;
        final icon = item['icon'] as IconData;
        final isSelected = name == selectedCategory;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index != _categories.length - 1 ? 8 : 0,
            ),
            child: GestureDetector(
              onTap: () => onChanged(name),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primarySoft
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: isSelected ? 1.6 : 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 15,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
