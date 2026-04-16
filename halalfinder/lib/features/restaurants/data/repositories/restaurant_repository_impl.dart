import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/restaurant.dart';
import '../../domain/repositories/restaurant_repository.dart';
import '../datasources/restaurant_remote_datasource.dart';
import '../datasources/restaurant_local_datasource.dart';
import '../models/restaurant_model.dart';

class RestaurantRepositoryImpl implements RestaurantRepository {
  final RestaurantRemoteDataSource remote;
  final RestaurantLocalDataSource local;

  RestaurantRepositoryImpl(this.remote, this.local);

  @override
  Future<Either<Failure, List<Restaurant>>> getRestaurants({
    String? city,
    String? category,
    bool? hasPrayerSpace,
    bool? isFamilyFriendly,
    HalalStatus? halalStatus,
    PriceLevel? priceLevel,
    int page = 0,
  }) async {
    try {
      final restaurants = await remote.getRestaurants(
        city: city,
        category: category,
        hasPrayerSpace: hasPrayerSpace,
        isFamilyFriendly: isFamilyFriendly,
        halalStatus: halalStatus,
        priceLevel: priceLevel,
        page: page,
      );
      await local.cacheRestaurants(restaurants);
      return Right(restaurants);
    } catch (_) {
      // Fallback to cache (offline mode)
      try {
        final cached = await local.getCachedRestaurants(city: city);
        if (cached.isNotEmpty) return Right(cached);
        // Return seed data if no cache
        return Right(RestaurantModel.seedData
            .where((r) => city == null || r.city == city)
            .toList());
      } catch (e) {
        return Left(NetworkFailure(e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, Restaurant>> getRestaurantById(String id) async {
    try {
      final restaurant = await remote.getRestaurantById(id);
      return Right(restaurant);
    } catch (_) {
      final cached = await local.getCachedRestaurantById(id);
      if (cached != null) return Right(cached);
      return const Left(NotFoundFailure());
    }
  }

  @override
  Future<Either<Failure, List<Restaurant>>> searchRestaurants(String query,
      {String? city}) async {
    try {
      final results = await remote.searchRestaurants(query, city: city);
      return Right(results);
    } catch (e) {
      // Client-side search on cached data
      final cached = await local.getCachedRestaurants(city: city);
      final filtered = cached
          .where((r) =>
              r.name.toLowerCase().contains(query.toLowerCase()) ||
              r.category.toLowerCase().contains(query.toLowerCase()) ||
              r.address.toLowerCase().contains(query.toLowerCase()))
          .toList();
      return Right(filtered);
    }
  }

  @override
  Future<Either<Failure, List<Restaurant>>> getNearbyRestaurants({
    required double latitude,
    required double longitude,
    double radiusInMeters = 5000,
  }) async {
    try {
      // Get all restaurants and filter by distance
      final all = await remote.getRestaurants();
      final nearby = all.where((r) {
        final dist = _calculateDistance(
            latitude, longitude, r.latitude, r.longitude);
        return dist <= radiusInMeters;
      }).toList();
      nearby.sort((a, b) {
        final da = _calculateDistance(
            latitude, longitude, a.latitude, a.longitude);
        final db = _calculateDistance(
            latitude, longitude, b.latitude, b.longitude);
        return da.compareTo(db);
      });
      return Right(nearby);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> submitRestaurant(
      Restaurant restaurant) async {
    try {
      await remote.submitRestaurant(restaurant as RestaurantModel);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Restaurant>>> getFeaturedRestaurants(
      {String? city}) async {
    try {
      final featured = await remote.getFeaturedRestaurants(city: city);
      return Right(featured);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<Restaurant>> watchRestaurants({String? city}) =>
      remote.watchRestaurants(city: city);

  // Haversine formula
  double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const r = 6371000.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = _sin2(dLat / 2) +
        _cos(_toRad(lat1)) * _cos(_toRad(lat2)) * _sin2(dLon / 2);
    return r * 2 * _atan2(_sqrt(a), _sqrt(1 - a));
  }

  double _toRad(double deg) => deg * 3.141592653589793 / 180;
  double _sin2(double x) => _sin(x) * _sin(x);
  double _sin(double x) => x - x * x * x / 6;
  double _cos(double x) => 1 - x * x / 2;
  double _sqrt(double x) => x <= 0 ? 0 : x * (1 - (x - 1) / 2);
  double _atan2(double y, double x) => x > 0 ? _atan(y / x) : 3.14159 / 2;
  double _atan(double x) => x - x * x * x / 3;
}
