import 'package:get_it/get_it.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/sign_in_with_email.dart';
import '../../features/auth/domain/usecases/sign_in_with_google.dart';
import '../../features/auth/domain/usecases/sign_up_with_email.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

import '../../features/restaurants/data/datasources/restaurant_remote_datasource.dart';
import '../../features/restaurants/data/datasources/restaurant_local_datasource.dart';
import '../../features/restaurants/data/repositories/restaurant_repository_impl.dart';
import '../../features/restaurants/domain/repositories/restaurant_repository.dart';
import '../../features/restaurants/domain/usecases/get_restaurants.dart';
import '../../features/restaurants/domain/usecases/get_restaurant_by_id.dart';
import '../../features/restaurants/domain/usecases/search_restaurants.dart';
import '../../features/restaurants/domain/usecases/submit_restaurant.dart';
import '../../features/restaurants/presentation/bloc/restaurant_bloc.dart';

import '../../features/reviews/data/datasources/review_remote_datasource.dart';
import '../../features/reviews/data/repositories/review_repository_impl.dart';
import '../../features/reviews/domain/repositories/review_repository.dart';
import '../../features/reviews/domain/usecases/add_review.dart';
import '../../features/reviews/domain/usecases/get_reviews.dart';
import '../../features/reviews/presentation/bloc/review_bloc.dart';

import '../../features/favorites/data/datasources/favorites_local_datasource.dart';
import '../../features/favorites/data/repositories/favorites_repository_impl.dart';
import '../../features/favorites/domain/repositories/favorites_repository.dart';
import '../../features/favorites/domain/usecases/toggle_favorite.dart';
import '../../features/favorites/domain/usecases/get_favorites.dart';
import '../../features/favorites/presentation/bloc/favorites_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  // External
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => prefs);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseStorage.instance);
  sl.registerLazySingleton(() => GoogleSignIn());

  // Auth
  sl.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl(), sl()));
  sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(sl()));
  sl.registerLazySingleton(() => SignInWithEmail(sl()));
  sl.registerLazySingleton(() => SignInWithGoogle(sl()));
  sl.registerLazySingleton(() => SignUpWithEmail(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerFactory(() => AuthBloc(
        signInWithEmail: sl(),
        signInWithGoogle: sl(),
        signUpWithEmail: sl(),
        signOut: sl(),
        firebaseAuth: sl(),
      ));

  // Restaurants
  sl.registerLazySingleton<RestaurantRemoteDataSource>(
      () => RestaurantRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<RestaurantLocalDataSource>(
      () => RestaurantLocalDataSourceImpl());
  sl.registerLazySingleton<RestaurantRepository>(
      () => RestaurantRepositoryImpl(sl(), sl()));
  sl.registerLazySingleton(() => GetRestaurants(sl()));
  sl.registerLazySingleton(() => GetRestaurantById(sl()));
  sl.registerLazySingleton(() => SearchRestaurants(sl()));
  sl.registerLazySingleton(() => SubmitRestaurant(sl()));
  sl.registerFactory(() => RestaurantBloc(
        getRestaurants: sl(),
        getRestaurantById: sl(),
        searchRestaurants: sl(),
        submitRestaurant: sl(),
      ));

  // Reviews
  sl.registerLazySingleton<ReviewRemoteDataSource>(
      () => ReviewRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<ReviewRepository>(
      () => ReviewRepositoryImpl(sl()));
  sl.registerLazySingleton(() => AddReview(sl()));
  sl.registerLazySingleton(() => GetReviews(sl()));
  sl.registerFactory(() => ReviewBloc(addReview: sl(), getReviews: sl()));

  // Favorites
  sl.registerLazySingleton<FavoritesLocalDataSource>(
      () => FavoritesLocalDataSourceImpl());
  sl.registerLazySingleton<FavoritesRepository>(
      () => FavoritesRepositoryImpl(sl()));
  sl.registerLazySingleton(() => ToggleFavorite(sl()));
  sl.registerLazySingleton(() => GetFavorites(sl()));
  sl.registerFactory(
      () => FavoritesBloc(toggleFavorite: sl(), getFavorites: sl()));
}
