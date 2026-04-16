import 'package:equatable/equatable.dart';

enum HalalStatus { adminVerified, communityTrusted, unverified, reported }

enum PriceLevel { budget, moderate, upscale }

class Restaurant extends Equatable {
  final String id;
  final String name;
  final String description;
  final String address;
  final String city; // dire_dawa | addis_ababa | harar
  final String category;
  final double latitude;
  final double longitude;
  final String? phoneNumber;
  final String? website;
  final List<String> photoUrls;
  final double rating;
  final int reviewCount;
  final HalalStatus halalStatus;
  final int halalConfidenceScore; // 0-100
  final bool hasPrayerSpace;
  final bool isFamilyFriendly;
  final bool isOpen;
  final PriceLevel priceLevel;
  final Map<String, String> openingHours;
  final bool isFeatured;
  final bool isSponsored;
  final DateTime createdAt;
  final String submittedBy;
  final List<String> tags;

  const Restaurant({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.city,
    required this.category,
    required this.latitude,
    required this.longitude,
    this.phoneNumber,
    this.website,
    this.photoUrls = const [],
    this.rating = 0.0,
    this.reviewCount = 0,
    this.halalStatus = HalalStatus.unverified,
    this.halalConfidenceScore = 0,
    this.hasPrayerSpace = false,
    this.isFamilyFriendly = false,
    this.isOpen = true,
    this.priceLevel = PriceLevel.moderate,
    this.openingHours = const {},
    this.isFeatured = false,
    this.isSponsored = false,
    required this.createdAt,
    required this.submittedBy,
    this.tags = const [],
  });

  String get halalStatusLabel {
    switch (halalStatus) {
      case HalalStatus.adminVerified:
        return 'Admin Verified';
      case HalalStatus.communityTrusted:
        return 'Community Trusted';
      case HalalStatus.unverified:
        return 'Unverified';
      case HalalStatus.reported:
        return 'Reported';
    }
  }

  String get priceLevelSymbol {
    switch (priceLevel) {
      case PriceLevel.budget:
        return '₿';
      case PriceLevel.moderate:
        return '₿₿';
      case PriceLevel.upscale:
        return '₿₿₿';
    }
  }

  @override
  List<Object?> get props => [id, name, city, latitude, longitude];
}
