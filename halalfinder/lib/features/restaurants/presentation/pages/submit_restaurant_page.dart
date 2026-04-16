import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/restaurant.dart';
import '../../data/models/restaurant_model.dart';
import '../bloc/restaurant_bloc.dart';

class SubmitRestaurantPage extends StatefulWidget {
  const SubmitRestaurantPage({super.key});

  @override
  State<SubmitRestaurantPage> createState() => _SubmitRestaurantPageState();
}

class _SubmitRestaurantPageState extends State<SubmitRestaurantPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String _selectedCity = AppConstants.defaultCity;
  String _selectedCategory = AppConstants.restaurantCategories.first;
  bool _hasPrayerSpace = false;
  bool _isFamilyFriendly = false;
  PriceLevel _priceLevel = PriceLevel.moderate;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RestaurantBloc>(),
      child: BlocConsumer<RestaurantBloc, RestaurantState>(
        listener: (context, state) {
          if (state is RestaurantSubmitted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    '🎉 Restaurant submitted! It will be reviewed by our team.'),
                backgroundColor: AppColors.success,
                duration: Duration(seconds: 4),
              ),
            );
            context.pop();
          }
          if (state is RestaurantError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.error),
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(title: const Text('Submit a Restaurant')),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Basic Information'),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Restaurant Name *',
                        prefixIcon: Icon(Icons.restaurant),
                      ),
                      validator: (v) =>
                          v!.isEmpty ? 'Name is required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _addressCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Address *',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator: (v) =>
                          v!.isEmpty ? 'Address is required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        prefixIcon: Icon(Icons.phone_outlined),
                        hintText: '+251...',
                      ),
                    ),
                    const SizedBox(height: 20),
                    _sectionTitle('Location'),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedCity,
                      decoration: const InputDecoration(
                        labelText: 'City *',
                        prefixIcon: Icon(Icons.location_city),
                      ),
                      items: AppConstants.ethiopianCities
                          .map((c) => DropdownMenuItem(
                                value: c['id'] as String,
                                child: Text(c['name'] as String,
                                    style:
                                        const TextStyle(fontFamily: 'Cairo')),
                              ))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedCity = v!),
                    ),
                    const SizedBox(height: 20),
                    _sectionTitle('Category & Details'),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Category *',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: AppConstants.restaurantCategories
                          .map((c) => DropdownMenuItem(
                                value: c,
                                child: Text(c,
                                    style:
                                        const TextStyle(fontFamily: 'Cairo')),
                              ))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedCategory = v!),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<PriceLevel>(
                      value: _priceLevel,
                      decoration: const InputDecoration(
                        labelText: 'Price Level',
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: PriceLevel.budget,
                            child: Text('Budget (₿)',
                                style: TextStyle(fontFamily: 'Cairo'))),
                        DropdownMenuItem(
                            value: PriceLevel.moderate,
                            child: Text('Moderate (₿₿)',
                                style: TextStyle(fontFamily: 'Cairo'))),
                        DropdownMenuItem(
                            value: PriceLevel.upscale,
                            child: Text('Upscale (₿₿₿)',
                                style: TextStyle(fontFamily: 'Cairo'))),
                      ],
                      onChanged: (v) =>
                          setState(() => _priceLevel = v!),
                    ),
                    const SizedBox(height: 20),
                    _sectionTitle('Features'),
                    const SizedBox(height: 8),
                    _ToggleTile(
                      icon: Icons.mosque,
                      title: 'Prayer Space Available',
                      value: _hasPrayerSpace,
                      onChanged: (v) =>
                          setState(() => _hasPrayerSpace = v),
                    ),
                    _ToggleTile(
                      icon: Icons.family_restroom,
                      title: 'Family Friendly',
                      value: _isFamilyFriendly,
                      onChanged: (v) =>
                          setState(() => _isFamilyFriendly = v),
                    ),
                    const SizedBox(height: 20),
                    _sectionTitle('Description'),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText:
                            'Describe the restaurant, its halal certification, specialties...',
                        hintStyle:
                            TextStyle(fontFamily: 'Cairo', fontSize: 13),
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: state is RestaurantLoading
                            ? null
                            : () => _submit(context),
                        icon: const Icon(Icons.send),
                        label: state is RestaurantLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : const Text('Submit for Review'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Center(
                      child: Text(
                        'Your submission will be reviewed by our team\nbefore being published.',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          color: AppColors.textHint,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(
        title,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      );

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    final restaurant = RestaurantModel(
      id: const Uuid().v4(),
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      city: _selectedCity,
      category: _selectedCategory,
      latitude: 0, // Will be geocoded by admin
      longitude: 0,
      phoneNumber: _phoneCtrl.text.trim().isEmpty
          ? null
          : _phoneCtrl.text.trim(),
      hasPrayerSpace: _hasPrayerSpace,
      isFamilyFriendly: _isFamilyFriendly,
      priceLevel: _priceLevel,
      createdAt: DateTime.now(),
      submittedBy: user?.uid ?? 'guest',
    );

    context.read<RestaurantBloc>().add(SubmitRestaurantEvent(restaurant));
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: SwitchListTile(
        secondary: Icon(icon, color: AppColors.primary),
        title: Text(title,
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 14)),
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primary,
      ),
    );
  }
}
