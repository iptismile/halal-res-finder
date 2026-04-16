import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/restaurant.dart';

abstract class RestaurantRepository {
  Future<Either<Failure, List<Restaurant>>> getRestaurants({
    String? city,
    String? category,
    bool? hasPrayerSpace,
    bool? isFamilyFriendly,
    HalalStatus? halalStatus,
    PriceLevel? priceLevel,
    int page = 0,
  });

  Future<Either<Failure, Restaurant>> getRestaurantById(String id);

  Future<Either<Failure, List<Restaurant>>> searchRestaurants(String query,
      {String? city});

  Future<Either<Failure, List<Restaurant>>> getNearbyRestaurants({
    required double latitude,
    required double longitude,
    double radiusInMeters = 5000,
  });

  Future<Either<Failure, void>> submitRestaurant(Restaurant restaurant);

  Future<Either<Failure, List<Restaurant>>> getFeaturedRestaurants(
      {String? city});

  Stream<List<Restaurant>> watchRestaurants({String? city});
}
