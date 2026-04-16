import 'dart:convert';
import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../restaurants/data/models/restaurant_model.dart';
import '../../../restaurants/domain/entities/restaurant.dart';

abstract class FavoritesLocalDataSource {
  Future<List<Restaurant>> getFavorites();
  Future<void> toggleFavorite(Restaurant restaurant);
  Future<bool> isFavorite(String restaurantId);
}

class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  Box get _box => Hive.box(AppConstants.favoritesBox);

  @override
  Future<List<Restaurant>> getFavorites() async {
    final favorites = <Restaurant>[];
    for (final key in _box.keys) {
      final json = _box.get(key);
      if (json != null) {
        try {
          final map = jsonDecode(json as String) as Map<String, dynamic>;
          favorites.add(_fromMap(map));
        } catch (_) {}
      }
    }
    return favorites;
  }

  @override
  Future<void> toggleFavorite(Restaurant restaurant) async {
    if (_box.containsKey(restaurant.id)) {
      await _box.delete(restaurant.id);
    } else {
      await _box.put(restaurant.id, jsonEncode(_toMap(restaurant)));
    }
  }

  @override
  Future<bool> isFavorite(String restaurantId) async =>
      _box.containsKey(restaurantId);

  Map<String, dynamic> _toMap(Restaurant r) => {
        'id': r.id,
        'name': r.name,
        'description': r.description,
        'address': r.address,
        'city': r.city,
        'category': r.category,
        'latitude': r.latitude,
        'longitude': r.longitude,
        'phoneNumber': r.phoneNumber,
        'photoUrls': r.photoUrls,
        'rating': r.rating,
        'reviewCount': r.reviewCount,
        'halalStatus': r.halalStatus.name,
        'halalConfidenceScore': r.halalConfidenceScore,
        'hasPrayerSpace': r.hasPrayerSpace,
        'isFamilyFriendly': r.isFamilyFriendly,
        'isOpen': r.isOpen,
        'priceLevel': r.priceLevel.name,
        'isFeatured': r.isFeatured,
        'isSponsored': r.isSponsored,
        'createdAt': r.createdAt.toIso8601String(),
        'submittedBy': r.submittedBy,
        'tags': r.tags,
      };

  Restaurant _fromMap(Map<String, dynamic> map) => RestaurantModel(
        id: map['id'],
        name: map['name'],
        description: map['description'],
        address: map['address'],
        city: map['city'],
        category: map['category'],
        latitude: map['latitude'],
        longitude: map['longitude'],
        phoneNumber: map['phoneNumber'],
        photoUrls: List<String>.from(map['photoUrls'] ?? []),
        rating: map['rating'],
        reviewCount: map['reviewCount'],
        halalStatus: HalalStatus.values.firstWhere(
            (e) => e.name == map['halalStatus'],
            orElse: () => HalalStatus.unverified),
        halalConfidenceScore: map['halalConfidenceScore'],
        hasPrayerSpace: map['hasPrayerSpace'],
        isFamilyFriendly: map['isFamilyFriendly'],
        isOpen: map['isOpen'],
        priceLevel: PriceLevel.values.firstWhere(
            (e) => e.name == map['priceLevel'],
            orElse: () => PriceLevel.moderate),
        isFeatured: map['isFeatured'],
        isSponsored: map['isSponsored'],
        createdAt: DateTime.parse(map['createdAt']),
        submittedBy: map['submittedBy'],
        tags: List<String>.from(map['tags'] ?? []),
      );
}
