import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/restaurant.dart';
import '../../domain/usecases/get_restaurants.dart';
import '../../domain/usecases/get_restaurant_by_id.dart';
import '../../domain/usecases/search_restaurants.dart';
import '../../domain/usecases/submit_restaurant.dart';

// Events
abstract class RestaurantEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadRestaurantsEvent extends RestaurantEvent {
  final String? city;
  final String? category;
  final bool? hasPrayerSpace;
  final bool? isFamilyFriendly;
  final HalalStatus? halalStatus;
  final PriceLevel? priceLevel;
  final bool refresh;

  LoadRestaurantsEvent({
    this.city,
    this.category,
    this.hasPrayerSpace,
    this.isFamilyFriendly,
    this.halalStatus,
    this.priceLevel,
    this.refresh = false,
  });

  @override
  List<Object?> get props =>
      [city, category, hasPrayerSpace, isFamilyFriendly, halalStatus, priceLevel];
}

class LoadRestaurantDetailEvent extends RestaurantEvent {
  final String id;
  LoadRestaurantDetailEvent(this.id);
  @override
  List<Object?> get props => [id];
}

class SearchRestaurantsEvent extends RestaurantEvent {
  final String query;
  final String? city;
  SearchRestaurantsEvent(this.query, {this.city});
  @override
  List<Object?> get props => [query, city];
}

class SubmitRestaurantEvent extends RestaurantEvent {
  final Restaurant restaurant;
  SubmitRestaurantEvent(this.restaurant);
  @override
  List<Object?> get props => [restaurant];
}

class ChangeCityEvent extends RestaurantEvent {
  final String city;
  ChangeCityEvent(this.city);
  @override
  List<Object?> get props => [city];
}

// States
abstract class RestaurantState extends Equatable {
  @override
  List<Object?> get props => [];
}

class RestaurantInitial extends RestaurantState {}

class RestaurantLoading extends RestaurantState {}

class RestaurantsLoaded extends RestaurantState {
  final List<Restaurant> restaurants;
  final String? selectedCity;
  final bool hasMore;

  RestaurantsLoaded({
    required this.restaurants,
    this.selectedCity,
    this.hasMore = false,
  });

  @override
  List<Object?> get props => [restaurants, selectedCity, hasMore];
}

class RestaurantDetailLoaded extends RestaurantState {
  final Restaurant restaurant;
  RestaurantDetailLoaded(this.restaurant);
  @override
  List<Object?> get props => [restaurant];
}

class RestaurantSearchResults extends RestaurantState {
  final List<Restaurant> results;
  final String query;
  RestaurantSearchResults(this.results, this.query);
  @override
  List<Object?> get props => [results, query];
}

class RestaurantSubmitted extends RestaurantState {}

class RestaurantError extends RestaurantState {
  final String message;
  RestaurantError(this.message);
  @override
  List<Object?> get props => [message];
}

// BLoC
class RestaurantBloc extends Bloc<RestaurantEvent, RestaurantState> {
  final GetRestaurants getRestaurants;
  final GetRestaurantById getRestaurantById;
  final SearchRestaurants searchRestaurants;
  final SubmitRestaurant submitRestaurant;

  String? _currentCity;

  RestaurantBloc({
    required this.getRestaurants,
    required this.getRestaurantById,
    required this.searchRestaurants,
    required this.submitRestaurant,
  }) : super(RestaurantInitial()) {
    on<LoadRestaurantsEvent>(_onLoadRestaurants);
    on<LoadRestaurantDetailEvent>(_onLoadDetail);
    on<SearchRestaurantsEvent>(_onSearch);
    on<SubmitRestaurantEvent>(_onSubmit);
    on<ChangeCityEvent>(_onChangeCity);
  }

  Future<void> _onLoadRestaurants(
      LoadRestaurantsEvent event, Emitter<RestaurantState> emit) async {
    emit(RestaurantLoading());
    _currentCity = event.city;
    final result = await getRestaurants(GetRestaurantsParams(
      city: event.city,
      category: event.category,
      hasPrayerSpace: event.hasPrayerSpace,
      isFamilyFriendly: event.isFamilyFriendly,
      halalStatus: event.halalStatus,
      priceLevel: event.priceLevel,
    ));
    result.fold(
      (failure) => emit(RestaurantError(failure.message)),
      (restaurants) => emit(RestaurantsLoaded(
        restaurants: restaurants,
        selectedCity: event.city,
        hasMore: restaurants.length >= 20,
      )),
    );
  }

  Future<void> _onLoadDetail(
      LoadRestaurantDetailEvent event, Emitter<RestaurantState> emit) async {
    emit(RestaurantLoading());
    final result = await getRestaurantById(event.id);
    result.fold(
      (failure) => emit(RestaurantError(failure.message)),
      (restaurant) => emit(RestaurantDetailLoaded(restaurant)),
    );
  }

  Future<void> _onSearch(
      SearchRestaurantsEvent event, Emitter<RestaurantState> emit) async {
    if (event.query.isEmpty) {
      add(LoadRestaurantsEvent(city: _currentCity));
      return;
    }
    emit(RestaurantLoading());
    final result =
        await searchRestaurants(event.query, city: event.city ?? _currentCity);
    result.fold(
      (failure) => emit(RestaurantError(failure.message)),
      (results) =>
          emit(RestaurantSearchResults(results, event.query)),
    );
  }

  Future<void> _onSubmit(
      SubmitRestaurantEvent event, Emitter<RestaurantState> emit) async {
    emit(RestaurantLoading());
    final result = await submitRestaurant(event.restaurant);
    result.fold(
      (failure) => emit(RestaurantError(failure.message)),
      (_) => emit(RestaurantSubmitted()),
    );
  }

  void _onChangeCity(ChangeCityEvent event, Emitter<RestaurantState> emit) {
    _currentCity = event.city;
    add(LoadRestaurantsEvent(city: event.city));
  }
}
