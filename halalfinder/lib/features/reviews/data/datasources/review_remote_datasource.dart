import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/review.dart';

abstract class ReviewRemoteDataSource {
  Future<void> addReview(Review review);
  Future<List<Review>> getReviews(String restaurantId);
}

class ReviewRemoteDataSourceImpl implements ReviewRemoteDataSource {
  final FirebaseFirestore firestore;
  ReviewRemoteDataSourceImpl(this.firestore);

  @override
  Future<void> addReview(Review review) async {
    final batch = firestore.batch();

    // Add review
    final reviewRef = firestore
        .collection(AppConstants.restaurantsCollection)
        .doc(review.restaurantId)
        .collection(AppConstants.reviewsCollection)
        .doc(review.id);

    batch.set(reviewRef, {
      'userId': review.userId,
      'userName': review.userName,
      'userPhotoUrl': review.userPhotoUrl,
      'rating': review.rating,
      'comment': review.comment,
      'photoUrls': review.photoUrls,
      'createdAt': FieldValue.serverTimestamp(),
      'isVerified': review.isVerified,
    });

    // Update restaurant rating (simplified — in production use Cloud Functions)
    final restaurantRef = firestore
        .collection(AppConstants.restaurantsCollection)
        .doc(review.restaurantId);

    batch.update(restaurantRef, {
      'reviewCount': FieldValue.increment(1),
    });

    await batch.commit();
  }

  @override
  Future<List<Review>> getReviews(String restaurantId) async {
    final snapshot = await firestore
        .collection(AppConstants.restaurantsCollection)
        .doc(restaurantId)
        .collection(AppConstants.reviewsCollection)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Review(
        id: doc.id,
        restaurantId: restaurantId,
        userId: data['userId'] ?? '',
        userName: data['userName'] ?? 'Anonymous',
        userPhotoUrl: data['userPhotoUrl'],
        rating: (data['rating'] ?? 0.0).toDouble(),
        comment: data['comment'] ?? '',
        photoUrls: List<String>.from(data['photoUrls'] ?? []),
        createdAt:
            (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        isVerified: data['isVerified'] ?? false,
      );
    }).toList();
  }
}
