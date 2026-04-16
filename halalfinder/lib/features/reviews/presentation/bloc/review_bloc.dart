import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/review.dart';
import '../../domain/usecases/add_review.dart';
import '../../domain/usecases/get_reviews.dart';

abstract class ReviewEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadReviewsEvent extends ReviewEvent {
  final String restaurantId;
  LoadReviewsEvent(this.restaurantId);
  @override
  List<Object?> get props => [restaurantId];
}

class AddReviewEvent extends ReviewEvent {
  final Review review;
  AddReviewEvent(this.review);
  @override
  List<Object?> get props => [review];
}

abstract class ReviewState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ReviewInitial extends ReviewState {}
class ReviewLoading extends ReviewState {}

class ReviewsLoaded extends ReviewState {
  final List<Review> reviews;
  ReviewsLoaded(this.reviews);
  @override
  List<Object?> get props => [reviews];
}

class ReviewAdded extends ReviewState {}

class ReviewError extends ReviewState {
  final String message;
  ReviewError(this.message);
  @override
  List<Object?> get props => [message];
}

class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  final AddReview addReview;
  final GetReviews getReviews;

  ReviewBloc({required this.addReview, required this.getReviews})
      : super(ReviewInitial()) {
    on<LoadReviewsEvent>(_onLoad);
    on<AddReviewEvent>(_onAdd);
  }

  Future<void> _onLoad(
      LoadReviewsEvent event, Emitter<ReviewState> emit) async {
    emit(ReviewLoading());
    final result = await getReviews(event.restaurantId);
    result.fold(
      (f) => emit(ReviewError(f.message)),
      (reviews) => emit(ReviewsLoaded(reviews)),
    );
  }

  Future<void> _onAdd(
      AddReviewEvent event, Emitter<ReviewState> emit) async {
    emit(ReviewLoading());
    final result = await addReview(event.review);
    result.fold(
      (f) => emit(ReviewError(f.message)),
      (_) => emit(ReviewAdded()),
    );
  }
}
