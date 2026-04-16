import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';

class CitySelector extends StatelessWidget {
  final String selectedCity;
  final ValueChanged<String> onCityChanged;

  const CitySelector({
    super.key,
    required this.selectedCity,
    required this.onCityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: AppConstants.ethiopianCities.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return _CityChip(
              label: 'All',
              isSelected: selectedCity == 'all',
              onTap: () => onCityChanged('all'),
              emoji: '🇪🇹',
            );
          }
          final city = AppConstants.ethiopianCities[i - 1];
          return _CityChip(
            label: city['name'] as String,
            isSelected: selectedCity == city['id'],
            onTap: () => onCityChanged(city['id'] as String),
            emoji: _cityEmoji(city['id'] as String),
          );
        },
      ),
    );
  }

  String _cityEmoji(String cityId) {
    switch (cityId) {
      case 'dire_dawa':
        return '🏙️';
      case 'addis_ababa':
        return '🌆';
      case 'harar':
        return '🕌';
      default:
        return '📍';
    }
  }
}

class _CityChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final String emoji;

  const _CityChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade200,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
