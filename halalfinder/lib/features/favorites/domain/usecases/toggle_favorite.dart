import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../restaurants/domain/entities/restaurant.dart';
import '../repositories/favorites_repository.dart';

class ToggleFavorite {
  final FavoritesRepository repository;
  ToggleFavorite(this.repository);

  Future<Either<Failure, void>> call(Restaurant restaurant) =>
      repository.toggleFavorite(restaurant);
}
