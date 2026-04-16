import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../restaurants/domain/entities/restaurant.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasources/favorites_local_datasource.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  final FavoritesLocalDataSource local;
  FavoritesRepositoryImpl(this.local);

  @override
  Future<Either<Failure, List<Restaurant>>> getFavorites() async {
    try {
      final favs = await local.getFavorites();
      return Right(favs);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> toggleFavorite(Restaurant restaurant) async {
    try {
      await local.toggleFavorite(restaurant);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<bool> isFavorite(String restaurantId) =>
      local.isFavorite(restaurantId);
}
