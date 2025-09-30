// lib/app/modules/shop/widgets/explore_chip.dart
import 'package:flutter/material.dart';
import 'package:map_me/theme/app_colors.dart';
import 'package:map_me/theme/app_styles.dart';

class ExploreChip extends StatelessWidget {
  final String text;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  const ExploreChip({
    Key? key,
    required this.text,
    required this.isSelected,
    required this.onSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(text),
      selected: isSelected,
      onSelected: onSelected,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : AppColors.neutral00,
        fontSize: AppStyles.body12.fontSize,
        fontWeight: AppStyles.body12.fontWeight,
      ),
      showCheckmark: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isSelected ? AppColors.primary10 : AppColors.neutral60,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      pressElevation: 0,
      color: MaterialStateProperty.resolveWith<Color?>((states) {
        if (states.contains(MaterialState.pressed)) 
          return AppColors.primary10.withOpacity(0.1);
        if (states.contains(MaterialState.selected)) 
          return AppColors.primary10;
        return Colors.white;
      }),
    );
  }
}