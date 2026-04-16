import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/restaurant.dart';
import '../bloc/restaurant_bloc.dart';
import '../widgets/halal_badge.dart';
import '../widgets/halal_confidence_meter.dart';
import '../widgets/photo_gallery.dart';
import '../../../favorites/presentation/bloc/favorites_bloc.dart';
import '../../../reviews/presentation/bloc/review_bloc.dart';

class RestaurantDetailPage extends StatefulWidget {
  final String restaurantId;
  const RestaurantDetailPage({super.key, required this.restaurantId});

  @override
  State<RestaurantDetailPage> createState() => _RestaurantDetailPageState();
}

class _RestaurantDetailPageState extends State<RestaurantDetailPage> {
  late RestaurantBloc _restaurantBloc;
  late FavoritesBloc _favoritesBloc;
  late ReviewBloc _reviewBloc;

  @override
  void initState() {
    super.initState();
    _restaurantBloc = sl<RestaurantBloc>()
      ..add(LoadRestaurantDetailEvent(widget.restaurantId));
    _favoritesBloc = sl<FavoritesBloc>()..add(LoadFavoritesEvent());
    _reviewBloc = sl<ReviewBloc>()
      ..add(LoadReviewsEvent(widget.restaurantId));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _restaurantBloc),
        BlocProvider.value(value: _favoritesBloc),
        BlocProvider.value(value: _reviewBloc),
      ],
      child: BlocBuilder<RestaurantBloc, RestaurantState>(
        builder: (context, state) {
          if (state is RestaurantLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (state is RestaurantDetailLoaded) {
            return _buildDetail(context, state.restaurant);
          }
          return Scaffold(
            appBar: AppBar(title: const Text('Restaurant')),
            body: const Center(child: Text('Not found')),
          );
        },
      ),
    );
  }

  Widget _buildDetail(BuildContext context, Restaurant r) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context, r),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + Halal badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(r.name,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 8),
                      HalalBadge(status: r.halalStatus),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Category + Price
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(r.category,
                            style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 13,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(width: 8),
                      Text(r.priceLevelSymbol,
                          style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: r.isOpen
                              ? AppColors.halalBadgeBg
                              : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          r.isOpen ? '● Open Now' : '● Closed',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: r.isOpen
                                ? AppColors.halalGreen
                                : Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Rating
                  Row(
                    children: [
                      RatingBarIndicator(
                        rating: r.rating,
                        itemBuilder: (_, __) =>
                            const Icon(Icons.star, color: AppColors.gold),
                        itemCount: 5,
                        itemSize: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${r.rating.toStringAsFixed(1)} (${r.reviewCount} reviews)',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Halal confidence meter
                  HalalConfidenceMeter(score: r.halalConfidenceScore),
                  const SizedBox(height: 20),
                  // Feature tags
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (r.hasPrayerSpace)
                        _FeatureTag(
                            icon: Icons.mosque,
                            label: 'Prayer Space',
                            color: AppColors.primary),
                      if (r.isFamilyFriendly)
                        _FeatureTag(
                            icon: Icons.family_restroom,
                            label: 'Family Friendly',
                            color: AppColors.info),
                      ...r.tags.take(4).map((tag) => _FeatureTag(
                          icon: Icons.label_outline,
                          label: tag,
                          color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Address
                  _InfoRow(
                      icon: Icons.location_on,
                      text: r.address,
                      color: AppColors.error),
                  if (r.phoneNumber != null)
                    _InfoRow(
                      icon: Icons.phone,
                      text: r.phoneNumber!,
                      color: AppColors.success,
                      onTap: () =>
                          launchUrl(Uri.parse('tel:${r.phoneNumber}')),
                    ),
                  const SizedBox(height: 20),
                  // Description
                  Text('About',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(r.description,
                      style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.6)),
                  const SizedBox(height: 24),
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _openDirections(r),
                          icon: const Icon(Icons.directions),
                          label: const Text('Directions'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              context.push('/add-review/${r.id}'),
                          icon: const Icon(Icons.rate_review_outlined),
                          label: const Text('Review'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Reviews section
                  Text('Reviews',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  BlocBuilder<ReviewBloc, ReviewState>(
                    builder: (context, state) {
                      if (state is ReviewsLoaded) {
                        if (state.reviews.isEmpty) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: Text('No reviews yet. Be the first!',
                                  style: TextStyle(
                                      fontFamily: 'Cairo',
                                      color: AppColors.textHint)),
                            ),
                          );
                        }
                        return Column(
                          children: state.reviews
                              .take(5)
                              .map((rev) => _ReviewCard(review: rev))
                              .toList(),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, Restaurant r) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: AppColors.primary,
      leading: IconButton(
        onPressed: () => context.pop(),
        icon: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
      ),
      actions: [
        BlocBuilder<FavoritesBloc, FavoritesState>(
          builder: (context, state) {
            final isFav = state is FavoritesLoaded &&
                state.favorites.any((f) => f.id == r.id);
            return IconButton(
              onPressed: () =>
                  _favoritesBloc.add(ToggleFavoriteEvent(r)),
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isFav ? Icons.favorite : Icons.favorite_outline,
                  color: isFav ? Colors.red : AppColors.textPrimary,
                ),
              ),
            );
          },
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: r.photoUrls.isNotEmpty
            ? PhotoGallery(photoUrls: r.photoUrls)
            : Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.restaurant, size: 80, color: Colors.white54),
                ),
              ),
      ),
    );
  }

  void _openDirections(Restaurant r) {
    final url =
        'https://www.google.com/maps/dir/?api=1&destination=${r.latitude},${r.longitude}';
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }
}

class _FeatureTag extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _FeatureTag(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final VoidCallback? onTap;

  const _InfoRow(
      {required this.icon,
      required this.text,
      required this.color,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text,
                  style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      color: onTap != null
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      decoration: onTap != null
                          ? TextDecoration.underline
                          : null)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final dynamic review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary.withOpacity(0.15),
                child: Text(
                  (review.userName as String? ?? 'U')[0].toUpperCase(),
                  style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(review.userName ?? 'Anonymous',
                    style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w600,
                        fontSize: 14)),
              ),
              RatingBarIndicator(
                rating: (review.rating as num).toDouble(),
                itemBuilder: (_, __) =>
                    const Icon(Icons.star, color: AppColors.gold),
                itemCount: 5,
                itemSize: 14,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(review.comment ?? '',
              style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.5)),
        ],
      ),
    );
  }
}
