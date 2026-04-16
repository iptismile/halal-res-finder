import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/restaurant.dart';
import '../repositories/restaurant_repository.dart';

class GetRestaurantsParams {
  final String? city;
  final String? category;
  final bool? hasPrayerSpace;
  final bool? isFamilyFriendly;
  final HalalStatus? halalStatus;
  final PriceLevel? priceLevel;
  final int page;

  const GetRestaurantsParams({
    this.city,
    this.category,
    this.hasPrayerSpace,
    this.isFamilyFriendly,
    this.halalStatus,
    this.priceLevel,
    this.page = 0,
  });
}

class GetRestaurants {
  final RestaurantRepository repository;
  GetRestaurants(this.repository);

  Future<Either<Failure, List<Restaurant>>> call(
          GetRestaurantsParams params) =>
      repository.getRestaurants(
        city: params.city,
        category: params.category,
        hasPrayerSpace: params.hasPrayerSpace,
        isFamilyFriendly: params.isFamilyFriendly,
        halalStatus: params.halalStatus,
        priceLevel: params.priceLevel,
        page: params.page,
      );
}
