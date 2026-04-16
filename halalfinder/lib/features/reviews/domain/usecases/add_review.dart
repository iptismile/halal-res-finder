import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/review.dart';
import '../repositories/review_repository.dart';

class AddReview {
  final ReviewRepository repository;
  AddReview(this.repository);

  Future<Either<Failure, void>> call(Review review) =>
      repository.addReview(review);
}
