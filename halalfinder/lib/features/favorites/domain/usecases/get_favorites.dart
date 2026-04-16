import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../restaurants/domain/entities/restaurant.dart';
import '../repositories/favorites_repository.dart';

class GetFavorites {
  final FavoritesRepository repository;
  GetFavorites(this.repository);

  Future<Either<Failure, List<Restaurant>>> call() =>
      repository.getFavorites();
}
