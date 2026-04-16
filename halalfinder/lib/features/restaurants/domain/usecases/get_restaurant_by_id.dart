import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/restaurant.dart';
import '../repositories/restaurant_repository.dart';

class GetRestaurantById {
  final RestaurantRepository repository;
  GetRestaurantById(this.repository);

  Future<Either<Failure, Restaurant>> call(String id) =>
      repository.getRestaurantById(id);
}
