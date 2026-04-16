import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../restaurants/domain/entities/restaurant.dart';
import '../../domain/usecases/toggle_favorite.dart';
import '../../domain/usecases/get_favorites.dart';

abstract class FavoritesEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadFavoritesEvent extends FavoritesEvent {}

class ToggleFavoriteEvent extends FavoritesEvent {
  final Restaurant restaurant;
  ToggleFavoriteEvent(this.restaurant);
  @override
  List<Object?> get props => [restaurant];
}

abstract class FavoritesState extends Equatable {
  @override
  List<Object?> get props => [];
}

class FavoritesInitial extends FavoritesState {}
class FavoritesLoading extends FavoritesState {}

class FavoritesLoaded extends FavoritesState {
  final List<Restaurant> favorites;
  FavoritesLoaded(this.favorites);
  @override
  List<Object?> get props => [favorites];
}

class FavoritesError extends FavoritesState {
  final String message;
  FavoritesError(this.message);
  @override
  List<Object?> get props => [message];
}

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  final ToggleFavorite toggleFavorite;
  final GetFavorites getFavorites;

  FavoritesBloc({required this.toggleFavorite, required this.getFavorites})
      : super(FavoritesInitial()) {
    on<LoadFavoritesEvent>(_onLoad);
    on<ToggleFavoriteEvent>(_onToggle);
  }

  Future<void> _onLoad(
      LoadFavoritesEvent event, Emitter<FavoritesState> emit) async {
    emit(FavoritesLoading());
    final result = await getFavorites();
    result.fold(
      (f) => emit(FavoritesError(f.message)),
      (favs) => emit(FavoritesLoaded(favs)),
    );
  }

  Future<void> _onToggle(
      ToggleFavoriteEvent event, Emitter<FavoritesState> emit) async {
    await toggleFavorite(event.restaurant);
    add(LoadFavoritesEvent());
  }
}
