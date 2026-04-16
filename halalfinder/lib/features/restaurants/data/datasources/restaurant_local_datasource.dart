import 'dart:convert';
import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/restaurant_model.dart';

abstract class RestaurantLocalDataSource {
  Future<List<RestaurantModel>> getCachedRestaurants({String? city});
  Future<void> cacheRestaurants(List<RestaurantModel> restaurants);
  Future<RestaurantModel?> getCachedRestaurantById(String id);
}

class RestaurantLocalDataSourceImpl implements RestaurantLocalDataSource {
  Box get _box => Hive.box(AppConstants.cachedRestaurantsBox);

  @override
  Future<List<RestaurantModel>> getCachedRestaurants({String? city}) async {
    final allKeys = _box.keys.where((k) => k.toString().startsWith('r_'));
    final restaurants = <RestaurantModel>[];

    for (final key in allKeys) {
      final json = _box.get(key);
      if (json != null) {
        try {
          // Simplified: store as JSON string
          final map = jsonDecode(json as String) as Map<String, dynamic>;
          final model = _fromMap(map);
          if (city == null || model.city == city) {
            restaurants.add(model);
          }
        } catch (_) {}
      }
    }
    return restaurants;
  }

  @override
  Future<void> cacheRestaurants(List<RestaurantModel> restaurants) async {
    for (final r in restaurants) {
      await _box.put('r_${r.id}', jsonEncode(_toMap(r)));
    }
  }

  @override
  Future<RestaurantModel?> getCachedRestaurantById(String id) async {
    final json = _box.get('r_$id');
    if (json == null) return null;
    try {
      final map = jsonDecode(json as String) as Map<String, dynamic>;
      return _fromMap(map);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _toMap(RestaurantModel r) => {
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

  RestaurantModel _fromMap(Map<String, dynamic> map) => RestaurantModel(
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
