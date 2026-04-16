import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/restaurant.dart';

class RestaurantModel extends Restaurant {
  const RestaurantModel({
    required super.id,
    required super.name,
    required super.description,
    required super.address,
    required super.city,
    required super.category,
    required super.latitude,
    required super.longitude,
    super.phoneNumber,
    super.website,
    super.photoUrls,
    super.rating,
    super.reviewCount,
    super.halalStatus,
    super.halalConfidenceScore,
    super.hasPrayerSpace,
    super.isFamilyFriendly,
    super.isOpen,
    super.priceLevel,
    super.openingHours,
    super.isFeatured,
    super.isSponsored,
    required super.createdAt,
    required super.submittedBy,
    super.tags,
  });

  factory RestaurantModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RestaurantModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      address: data['address'] ?? '',
      city: data['city'] ?? 'dire_dawa',
      category: data['category'] ?? 'Restaurant',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
      phoneNumber: data['phoneNumber'],
      website: data['website'],
      photoUrls: List<String>.from(data['photoUrls'] ?? []),
      rating: (data['rating'] ?? 0.0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      halalStatus: _parseHalalStatus(data['halalStatus']),
      halalConfidenceScore: data['halalConfidenceScore'] ?? 0,
      hasPrayerSpace: data['hasPrayerSpace'] ?? false,
      isFamilyFriendly: data['isFamilyFriendly'] ?? false,
      isOpen: data['isOpen'] ?? true,
      priceLevel: _parsePriceLevel(data['priceLevel']),
      openingHours: Map<String, String>.from(data['openingHours'] ?? {}),
      isFeatured: data['isFeatured'] ?? false,
      isSponsored: data['isSponsored'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      submittedBy: data['submittedBy'] ?? '',
      tags: List<String>.from(data['tags'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'description': description,
        'address': address,
        'city': city,
        'category': category,
        'latitude': latitude,
        'longitude': longitude,
        'phoneNumber': phoneNumber,
        'website': website,
        'photoUrls': photoUrls,
        'rating': rating,
        'reviewCount': reviewCount,
        'halalStatus': halalStatus.name,
        'halalConfidenceScore': halalConfidenceScore,
        'hasPrayerSpace': hasPrayerSpace,
        'isFamilyFriendly': isFamilyFriendly,
        'isOpen': isOpen,
        'priceLevel': priceLevel.name,
        'openingHours': openingHours,
        'isFeatured': isFeatured,
        'isSponsored': isSponsored,
        'createdAt': Timestamp.fromDate(createdAt),
        'submittedBy': submittedBy,
        'tags': tags,
        // Geohash for geo queries
        'location': GeoPoint(latitude, longitude),
      };

  static HalalStatus _parseHalalStatus(String? value) {
    switch (value) {
      case 'adminVerified':
        return HalalStatus.adminVerified;
      case 'communityTrusted':
        return HalalStatus.communityTrusted;
      case 'reported':
        return HalalStatus.reported;
      default:
        return HalalStatus.unverified;
    }
  }

  static PriceLevel _parsePriceLevel(String? value) {
    switch (value) {
      case 'budget':
        return PriceLevel.budget;
      case 'upscale':
        return PriceLevel.upscale;
      default:
        return PriceLevel.moderate;
    }
  }

  // Sample seed data for Ethiopia cities
  static List<RestaurantModel> get seedData => [
        RestaurantModel(
          id: 'dd_001',
          name: 'Al-Nour Restaurant',
          description:
              'Authentic Ethiopian halal cuisine with traditional injera and tibs. Family-owned since 1995.',
          address: 'Kezira, Dire Dawa',
          city: 'dire_dawa',
          category: 'Traditional',
          latitude: 9.5931,
          longitude: 41.8661,
          phoneNumber: '+251911234567',
          photoUrls: [],
          rating: 4.8,
          reviewCount: 124,
          halalStatus: HalalStatus.adminVerified,
          halalConfidenceScore: 98,
          hasPrayerSpace: true,
          isFamilyFriendly: true,
          isOpen: true,
          priceLevel: PriceLevel.moderate,
          isFeatured: true,
          createdAt: DateTime(2024, 1, 1),
          submittedBy: 'admin',
          tags: ['injera', 'tibs', 'traditional', 'family'],
        ),
        RestaurantModel(
          id: 'dd_002',
          name: 'Bismillah Grill',
          description:
              'Best grilled meats in Dire Dawa. Halal certified with fresh ingredients daily.',
          address: 'Sabian, Dire Dawa',
          city: 'dire_dawa',
          category: 'Grill',
          latitude: 9.5950,
          longitude: 41.8700,
          phoneNumber: '+251922345678',
          photoUrls: [],
          rating: 4.6,
          reviewCount: 89,
          halalStatus: HalalStatus.adminVerified,
          halalConfidenceScore: 95,
          hasPrayerSpace: false,
          isFamilyFriendly: true,
          isOpen: true,
          priceLevel: PriceLevel.moderate,
          isFeatured: true,
          createdAt: DateTime(2024, 2, 1),
          submittedBy: 'admin',
          tags: ['grill', 'meat', 'tibs'],
        ),
        RestaurantModel(
          id: 'aa_001',
          name: 'Habesha Halal Kitchen',
          description:
              'Premium halal dining in the heart of Addis Ababa. International and local cuisine.',
          address: 'Bole, Addis Ababa',
          city: 'addis_ababa',
          category: 'Restaurant',
          latitude: 9.0320,
          longitude: 38.7469,
          phoneNumber: '+251911111111',
          photoUrls: [],
          rating: 4.7,
          reviewCount: 210,
          halalStatus: HalalStatus.adminVerified,
          halalConfidenceScore: 97,
          hasPrayerSpace: true,
          isFamilyFriendly: true,
          isOpen: true,
          priceLevel: PriceLevel.upscale,
          isFeatured: true,
          isSponsored: true,
          createdAt: DateTime(2024, 1, 15),
          submittedBy: 'admin',
          tags: ['premium', 'international', 'bole'],
        ),
        RestaurantModel(
          id: 'hr_001',
          name: 'Jugol Halal Cafe',
          description:
              'Inside the ancient walled city of Harar. Traditional Harari food and coffee.',
          address: 'Jugol Old City, Harar',
          city: 'harar',
          category: 'Cafe',
          latitude: 9.3119,
          longitude: 42.1197,
          phoneNumber: '+251933333333',
          photoUrls: [],
          rating: 4.9,
          reviewCount: 67,
          halalStatus: HalalStatus.adminVerified,
          halalConfidenceScore: 99,
          hasPrayerSpace: true,
          isFamilyFriendly: true,
          isOpen: true,
          priceLevel: PriceLevel.budget,
          isFeatured: true,
          createdAt: DateTime(2024, 3, 1),
          submittedBy: 'admin',
          tags: ['harari', 'coffee', 'traditional', 'historic'],
        ),
      ];
}
