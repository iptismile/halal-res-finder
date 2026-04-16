import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../restaurants/domain/entities/restaurant.dart';

abstract class FavoritesRepository {
  Future<Either<Failure, List<Restaurant>>> getFavorites();
  Future<Either<Failure, void>> toggleFavorite(Restaurant restaurant);
  Future<bool> isFavorite(String restaurantId);
}
