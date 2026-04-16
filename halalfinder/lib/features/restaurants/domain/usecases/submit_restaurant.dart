import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/restaurant.dart';
import '../repositories/restaurant_repository.dart';

class SubmitRestaurant {
  final RestaurantRepository repository;
  SubmitRestaurant(this.repository);

  Future<Either<Failure, void>> call(Restaurant restaurant) =>
      repository.submitRestaurant(restaurant);
}
