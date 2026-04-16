import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/restaurant.dart';
import '../models/restaurant_model.dart';

abstract class RestaurantRemoteDataSource {
  Future<List<RestaurantModel>> getRestaurants({
    String? city,
    String? category,
    bool? hasPrayerSpace,
    bool? isFamilyFriendly,
    HalalStatus? halalStatus,
    PriceLevel? priceLevel,
    int page = 0,
  });

  Future<RestaurantModel> getRestaurantById(String id);
  Future<List<RestaurantModel>> searchRestaurants(String query, {String? city});
  Future<void> submitRestaurant(RestaurantModel restaurant);
  Future<List<RestaurantModel>> getFeaturedRestaurants({String? city});
  Stream<List<RestaurantModel>> watchRestaurants({String? city});
}

class RestaurantRemoteDataSourceImpl implements RestaurantRemoteDataSource {
  final FirebaseFirestore firestore;

  RestaurantRemoteDataSourceImpl(this.firestore);

  CollectionReference get _col =>
      firestore.collection(AppConstants.restaurantsCollection);

  @override
  Future<List<RestaurantModel>> getRestaurants({
    String? city,
    String? category,
    bool? hasPrayerSpace,
    bool? isFamilyFriendly,
    HalalStatus? halalStatus,
    PriceLevel? priceLevel,
    int page = 0,
  }) async {
    Query query = _col.where('isApproved', isEqualTo: true);

    if (city != null) query = query.where('city', isEqualTo: city);
    if (category != null) query = query.where('category', isEqualTo: category);
    if (hasPrayerSpace == true) {
      query = query.where('hasPrayerSpace', isEqualTo: true);
    }
    if (isFamilyFriendly == true) {
      query = query.where('isFamilyFriendly', isEqualTo: true);
    }
    if (halalStatus != null) {
      query = query.where('halalStatus', isEqualTo: halalStatus.name);
    }
    if (priceLevel != null) {
      query = query.where('priceLevel', isEqualTo: priceLevel.name);
    }

    query = query
        .orderBy('isFeatured', descending: true)
        .orderBy('rating', descending: true)
        .limit(AppConstants.pageSize)
        .startAt([page * AppConstants.pageSize]);

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => RestaurantModel.fromFirestore(doc))
        .toList();
  }

  @override
  Future<RestaurantModel> getRestaurantById(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) throw Exception('Restaurant not found');
    return RestaurantModel.fromFirestore(doc);
  }

  @override
  Future<List<RestaurantModel>> searchRestaurants(String query,
      {String? city}) async {
    // Firestore doesn't support full-text search natively
    // Using name prefix search + client-side filtering
    Query q = _col
        .where('isApproved', isEqualTo: true)
        .where('nameLower', isGreaterThanOrEqualTo: query.toLowerCase())
        .where('nameLower', isLessThan: '${query.toLowerCase()}\uf8ff')
        .limit(30);

    if (city != null) q = q.where('city', isEqualTo: city);

    final snapshot = await q.get();
    return snapshot.docs
        .map((doc) => RestaurantModel.fromFirestore(doc))
        .toList();
  }

  @override
  Future<void> submitRestaurant(RestaurantModel restaurant) async {
    final data = restaurant.toFirestore();
    data['isApproved'] = false; // Pending admin review
    data['nameLower'] = restaurant.name.toLowerCase();
    await firestore
        .collection(AppConstants.submissionsCollection)
        .add(data);
  }

  @override
  Future<List<RestaurantModel>> getFeaturedRestaurants({String? city}) async {
    Query q = _col
        .where('isApproved', isEqualTo: true)
        .where('isFeatured', isEqualTo: true)
        .orderBy('rating', descending: true)
        .limit(10);

    if (city != null) q = q.where('city', isEqualTo: city);

    final snapshot = await q.get();
    return snapshot.docs
        .map((doc) => RestaurantModel.fromFirestore(doc))
        .toList();
  }

  @override
  Stream<List<RestaurantModel>> watchRestaurants({String? city}) {
    Query q = _col
        .where('isApproved', isEqualTo: true)
        .orderBy('rating', descending: true)
        .limit(AppConstants.pageSize);

    if (city != null) q = q.where('city', isEqualTo: city);

    return q.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => RestaurantModel.fromFirestore(doc))
        .toList());
  }
}
