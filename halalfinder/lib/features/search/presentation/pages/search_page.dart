import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../restaurants/presentation/bloc/restaurant_bloc.dart';
import '../../../home/presentation/widgets/restaurant_list_tile.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchCtrl = TextEditingController();
  late RestaurantBloc _bloc;
  String? _selectedCity;

  final _recentSearches = ['Injera', 'Grill', 'Dire Dawa', 'Halal Cafe'];

  @override
  void initState() {
    super.initState();
    _bloc = sl<RestaurantBloc>();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        appBar: AppBar(
          title: TextField(
            controller: _searchCtrl,
            autofocus: true,
            style: const TextStyle(fontFamily: 'Cairo', color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search halal restaurants...',
              hintStyle:
                  TextStyle(color: Colors.white.withOpacity(0.7), fontFamily: 'Cairo'),
              border: InputBorder.none,
              filled: false,
            ),
            onChanged: (q) {
              if (q.length >= 2) {
                _bloc.add(SearchRestaurantsEvent(q, city: _selectedCity));
              } else if (q.isEmpty) {
                _bloc.add(LoadRestaurantsEvent(city: _selectedCity));
              }
            },
          ),
          actions: [
            // City filter
            PopupMenuButton<String>(
              icon: const Icon(Icons.filter_list, color: Colors.white),
              onSelected: (city) {
                setState(() => _selectedCity = city == 'all' ? null : city);
                if (_searchCtrl.text.isNotEmpty) {
                  _bloc.add(SearchRestaurantsEvent(_searchCtrl.text,
                      city: _selectedCity));
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'all', child: Text('All Cities')),
                ...AppConstants.ethiopianCities.map((c) => PopupMenuItem(
                      value: c['id'] as String,
                      child: Text(c['name'] as String),
                    )),
              ],
            ),
          ],
        ),
        body: BlocBuilder<RestaurantBloc, RestaurantState>(
          builder: (context, state) {
            if (state is RestaurantInitial) {
              return _buildRecentSearches();
            }
            if (state is RestaurantLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is RestaurantSearchResults) {
              if (state.results.isEmpty) {
                return _buildEmpty(state.query);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Text(
                      '${state.results.length} results for "${state.query}"',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: state.results.length,
                      itemBuilder: (context, i) => RestaurantListTile(
                        restaurant: state.results[i],
                        onTap: () =>
                            context.push('/restaurant/${state.results[i].id}'),
                      ),
                    ),
                  ),
                ],
              );
            }
            if (state is RestaurantsLoaded) {
              return ListView.builder(
                itemCount: state.restaurants.length,
                itemBuilder: (context, i) => RestaurantListTile(
                  restaurant: state.restaurants[i],
                  onTap: () =>
                      context.push('/restaurant/${state.restaurants[i].id}'),
                ),
              );
            }
            return _buildRecentSearches();
          },
        ),
      ),
    );
  }

  Widget _buildRecentSearches() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Recent Searches',
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _recentSearches
                .map((s) => GestureDetector(
                      onTap: () {
                        _searchCtrl.text = s;
                        _bloc.add(SearchRestaurantsEvent(s));
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.history,
                                size: 14, color: AppColors.textHint),
                            const SizedBox(width: 6),
                            Text(s,
                                style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 13,
                                    color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 24),
          const Text('Popular Categories',
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ...AppConstants.restaurantCategories.take(6).map((cat) =>
              ListTile(
                leading: const Icon(Icons.restaurant,
                    color: AppColors.primary),
                title: Text(cat,
                    style: const TextStyle(fontFamily: 'Cairo')),
                trailing: const Icon(Icons.arrow_forward_ios,
                    size: 14, color: AppColors.textHint),
                onTap: () {
                  _searchCtrl.text = cat;
                  _bloc.add(SearchRestaurantsEvent(cat));
                },
              )),
        ],
      ),
    );
  }

  Widget _buildEmpty(String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 64, color: AppColors.textHint),
          const SizedBox(height: 16),
          Text('No results for "$query"',
              style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          const Text('Try a different search term or city',
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  color: AppColors.textHint)),
        ],
      ),
    );
  }
}
