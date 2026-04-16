import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../restaurants/presentation/bloc/restaurant_bloc.dart';
import '../../../restaurants/domain/entities/restaurant.dart';
import '../widgets/city_selector.dart';
import '../widgets/featured_card.dart';
import '../widgets/category_chips.dart';
import '../widgets/restaurant_list_tile.dart';
import '../widgets/halal_banner.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late RestaurantBloc _bloc;
  String _selectedCity = AppConstants.defaultCity;

  @override
  void initState() {
    super.initState();
    _bloc = sl<RestaurantBloc>();
    _loadSavedCity();
  }

  Future<void> _loadSavedCity() async {
    final prefs = sl<SharedPreferences>();
    final city = prefs.getString(AppConstants.selectedCityKey) ??
        AppConstants.defaultCity;
    setState(() => _selectedCity = city);
    _bloc.add(LoadRestaurantsEvent(city: city));
  }

  void _onCityChanged(String city) async {
    final prefs = sl<SharedPreferences>();
    await prefs.setString(AppConstants.selectedCityKey, city);
    setState(() => _selectedCity = city);
    _bloc.add(ChangeCityEvent(city));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: CustomScrollView(
          slivers: [
            _buildAppBar(context, l10n),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  CitySelector(
                    selectedCity: _selectedCity,
                    onCityChanged: _onCityChanged,
                  ),
                  const SizedBox(height: 16),
                  const HalalBanner(),
                  const SizedBox(height: 20),
                  _buildSectionHeader(context, l10n.featured, '/restaurants'),
                ],
              ),
            ),
            _buildFeaturedSection(),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  CategoryChips(
                    onCategorySelected: (cat) {
                      _bloc.add(LoadRestaurantsEvent(
                          city: _selectedCity, category: cat));
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildSectionHeader(context, l10n.topRated, '/restaurants'),
                ],
              ),
            ),
            _buildRestaurantList(),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push('/submit-restaurant'),
          backgroundColor: AppColors.gold,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_business),
          label: Text(l10n.submitRestaurant,
              style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, AppLocalizations l10n) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: true,
      pinned: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryDark, AppColors.primary],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      // Logo
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.mosque,
                            color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'HalalFinder',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => context.push('/scanner'),
                        icon: const Icon(Icons.qr_code_scanner,
                            color: Colors.white),
                        tooltip: 'Scan Barcode',
                      ),
                      IconButton(
                        onPressed: () => context.push('/search'),
                        icon: const Icon(Icons.search, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
      BuildContext context, String title, String route) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  )),
          TextButton(
            onPressed: () => context.push(route),
            child: Text(
              'See All',
              style: TextStyle(
                color: AppColors.primary,
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedSection() {
    return BlocBuilder<RestaurantBloc, RestaurantState>(
      builder: (context, state) {
        if (state is RestaurantLoading) {
          return SliverToBoxAdapter(
            child: SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: 3,
                itemBuilder: (_, __) => const _ShimmerCard(),
              ),
            ),
          );
        }
        if (state is RestaurantsLoaded) {
          final featured =
              state.restaurants.where((r) => r.isFeatured).take(5).toList();
          return SliverToBoxAdapter(
            child: SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: featured.length,
                itemBuilder: (context, i) => FeaturedCard(
                  restaurant: featured[i],
                  onTap: () =>
                      context.push('/restaurant/${featured[i].id}'),
                ),
              ),
            ),
          );
        }
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      },
    );
  }

  Widget _buildRestaurantList() {
    return BlocBuilder<RestaurantBloc, RestaurantState>(
      builder: (context, state) {
        if (state is RestaurantLoading) {
          return SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, __) => const _ShimmerTile(),
              childCount: 5,
            ),
          );
        }
        if (state is RestaurantsLoaded) {
          return SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => RestaurantListTile(
                restaurant: state.restaurants[i],
                onTap: () => context
                    .push('/restaurant/${state.restaurants[i].id}'),
              ),
              childCount: state.restaurants.length,
            ),
          );
        }
        if (state is RestaurantError) {
          return SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    const Icon(Icons.wifi_off,
                        size: 48, color: AppColors.textHint),
                    const SizedBox(height: 12),
                    Text(state.message,
                        style: const TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => _bloc
                          .add(LoadRestaurantsEvent(city: _selectedCity)),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      },
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}

class _ShimmerTile extends StatelessWidget {
  const _ShimmerTile();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      height: 90,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
