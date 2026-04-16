import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/restaurant_bloc.dart';
import '../../../home/presentation/widgets/restaurant_list_tile.dart';
import '../../../home/presentation/widgets/city_selector.dart';
import '../widgets/filter_bottom_sheet.dart';

class RestaurantListPage extends StatefulWidget {
  const RestaurantListPage({super.key});

  @override
  State<RestaurantListPage> createState() => _RestaurantListPageState();
}

class _RestaurantListPageState extends State<RestaurantListPage> {
  late RestaurantBloc _bloc;
  String? _selectedCity;

  @override
  void initState() {
    super.initState();
    _bloc = sl<RestaurantBloc>()..add(LoadRestaurantsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('All Restaurants'),
          actions: [
            IconButton(
              onPressed: () => _showFilters(context),
              icon: const Icon(Icons.tune),
            ),
          ],
        ),
        body: Column(
          children: [
            CitySelector(
              selectedCity: _selectedCity ?? 'all',
              onCityChanged: (city) {
                setState(() =>
                    _selectedCity = city == 'all' ? null : city);
                _bloc.add(LoadRestaurantsEvent(city: _selectedCity));
              },
            ),
            const SizedBox(height: 8),
            Expanded(
              child: BlocBuilder<RestaurantBloc, RestaurantState>(
                builder: (context, state) {
                  if (state is RestaurantLoading) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }
                  if (state is RestaurantsLoaded) {
                    return ListView.builder(
                      itemCount: state.restaurants.length,
                      itemBuilder: (context, i) => RestaurantListTile(
                        restaurant: state.restaurants[i],
                        onTap: () => context.push(
                            '/restaurant/${state.restaurants[i].id}'),
                      ),
                    );
                  }
                  if (state is RestaurantError) {
                    return Center(child: Text(state.message));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilters(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => FilterBottomSheet(
        onApply: (params) {
          _bloc.add(LoadRestaurantsEvent(
            city: _selectedCity,
            hasPrayerSpace: params['hasPrayerSpace'],
            isFamilyFriendly: params['isFamilyFriendly'],
          ));
        },
      ),
    );
  }
}
