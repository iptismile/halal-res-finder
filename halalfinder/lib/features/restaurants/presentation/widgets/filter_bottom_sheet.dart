import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/restaurant.dart';

class FilterBottomSheet extends StatefulWidget {
  final ValueChanged<Map<String, dynamic>> onApply;

  const FilterBottomSheet({super.key, required this.onApply});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  bool _hasPrayerSpace = false;
  bool _isFamilyFriendly = false;
  bool _adminVerifiedOnly = false;
  PriceLevel? _priceLevel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Filters',
                  style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20,
                      fontWeight: FontWeight.w700)),
              TextButton(
                onPressed: () => setState(() {
                  _hasPrayerSpace = false;
                  _isFamilyFriendly = false;
                  _adminVerifiedOnly = false;
                  _priceLevel = null;
                }),
                child: const Text('Clear All',
                    style: TextStyle(
                        fontFamily: 'Cairo', color: AppColors.error)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Features',
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          _FilterChip(
            label: '🕌 Prayer Space',
            selected: _hasPrayerSpace,
            onSelected: (v) => setState(() => _hasPrayerSpace = v),
          ),
          _FilterChip(
            label: '👨‍👩‍👧 Family Friendly',
            selected: _isFamilyFriendly,
            onSelected: (v) => setState(() => _isFamilyFriendly = v),
          ),
          _FilterChip(
            label: '✅ Admin Verified Only',
            selected: _adminVerifiedOnly,
            onSelected: (v) => setState(() => _adminVerifiedOnly = v),
          ),
          const SizedBox(height: 16),
          const Text('Price Level',
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Row(
            children: [
              _PriceChip(
                  label: '₿',
                  selected: _priceLevel == PriceLevel.budget,
                  onTap: () => setState(() => _priceLevel =
                      _priceLevel == PriceLevel.budget
                          ? null
                          : PriceLevel.budget)),
              const SizedBox(width: 8),
              _PriceChip(
                  label: '₿₿',
                  selected: _priceLevel == PriceLevel.moderate,
                  onTap: () => setState(() => _priceLevel =
                      _priceLevel == PriceLevel.moderate
                          ? null
                          : PriceLevel.moderate)),
              const SizedBox(width: 8),
              _PriceChip(
                  label: '₿₿₿',
                  selected: _priceLevel == PriceLevel.upscale,
                  onTap: () => setState(() => _priceLevel =
                      _priceLevel == PriceLevel.upscale
                          ? null
                          : PriceLevel.upscale)),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                widget.onApply({
                  'hasPrayerSpace': _hasPrayerSpace ? true : null,
                  'isFamilyFriendly': _isFamilyFriendly ? true : null,
                  'halalStatus': _adminVerifiedOnly
                      ? HalalStatus.adminVerified
                      : null,
                  'priceLevel': _priceLevel,
                });
                Navigator.pop(context);
              },
              child: const Text('Apply Filters'),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const _FilterChip(
      {required this.label,
      required this.selected,
      required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onSelected(!selected),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withOpacity(0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.grey.shade200,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected)
              const Icon(Icons.check, size: 16, color: AppColors.primary),
            if (selected) const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    color: selected
                        ? AppColors.primary
                        : AppColors.textPrimary,
                    fontWeight: selected
                        ? FontWeight.w600
                        : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}

class _PriceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PriceChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.grey.shade200,
          ),
        ),
        child: Text(label,
            style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.textPrimary)),
      ),
    );
  }
}
