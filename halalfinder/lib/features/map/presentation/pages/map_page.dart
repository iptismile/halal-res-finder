import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../restaurants/domain/entities/restaurant.dart';
import '../../../restaurants/presentation/bloc/restaurant_bloc.dart';
import '../widgets/map_restaurant_sheet.dart';
import '../widgets/map_city_fab.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  GoogleMapController? _mapController;
  late RestaurantBloc _bloc;
  String _selectedCity = AppConstants.defaultCity;
  Set<Marker> _markers = {};
  Restaurant? _selectedRestaurant;
  Position? _userPosition;

  @override
  void initState() {
    super.initState();
    _bloc = sl<RestaurantBloc>()
      ..add(LoadRestaurantsEvent(city: _selectedCity));
    _getUserLocation();
  }

  Future<void> _getUserLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      final pos = await Geolocator.getCurrentPosition();
      setState(() => _userPosition = pos);
    } catch (_) {}
  }

  void _buildMarkers(List<Restaurant> restaurants) {
    final markers = restaurants.map((r) {
      return Marker(
        markerId: MarkerId(r.id),
        position: LatLng(r.latitude, r.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          r.halalStatus == HalalStatus.adminVerified
              ? BitmapDescriptor.hueGreen
              : r.halalStatus == HalalStatus.communityTrusted
                  ? BitmapDescriptor.hueAzure
                  : BitmapDescriptor.hueOrange,
        ),
        infoWindow: InfoWindow(title: r.name, snippet: r.category),
        onTap: () => setState(() => _selectedRestaurant = r),
      );
    }).toSet();
    setState(() => _markers = markers);
  }

  void _moveTo(String cityId) {
    final city = AppConstants.ethiopianCities
        .firstWhere((c) => c['id'] == cityId);
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(city['lat'] as double, city['lng'] as double),
          zoom: city['zoom'] as double,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final defaultCity = AppConstants.ethiopianCities
        .firstWhere((c) => c['id'] == _selectedCity);

    return BlocProvider.value(
      value: _bloc,
      child: BlocListener<RestaurantBloc, RestaurantState>(
        listener: (context, state) {
          if (state is RestaurantsLoaded) {
            _buildMarkers(state.restaurants);
          }
        },
        child: Scaffold(
          body: Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(
                    defaultCity['lat'] as double,
                    defaultCity['lng'] as double,
                  ),
                  zoom: defaultCity['zoom'] as double,
                ),
                onMapCreated: (controller) {
                  _mapController = controller;
                  _applyMapStyle(controller);
                },
                markers: _markers,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                onTap: (_) => setState(() => _selectedRestaurant = null),
              ),

              // Top bar
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => context.push('/search'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.search,
                                      color: AppColors.textHint, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Search halal restaurants...',
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 14,
                                      color: AppColors.textHint,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // City FABs
              Positioned(
                top: 100,
                right: 16,
                child: MapCityFab(
                  selectedCity: _selectedCity,
                  onCitySelected: (city) {
                    setState(() => _selectedCity = city);
                    _moveTo(city);
                    _bloc.add(ChangeCityEvent(city));
                  },
                ),
              ),

              // My location button
              Positioned(
                bottom: _selectedRestaurant != null ? 280 : 100,
                right: 16,
                child: FloatingActionButton.small(
                  heroTag: 'location',
                  onPressed: () {
                    if (_userPosition != null) {
                      _mapController?.animateCamera(
                        CameraUpdate.newLatLngZoom(
                          LatLng(_userPosition!.latitude,
                              _userPosition!.longitude),
                          15,
                        ),
                      );
                    }
                  },
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.my_location,
                      color: AppColors.primary),
                ),
              ),

              // Legend
              Positioned(
                bottom: _selectedRestaurant != null ? 280 : 100,
                left: 16,
                child: _buildLegend(),
              ),

              // Restaurant bottom sheet
              if (_selectedRestaurant != null)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: MapRestaurantSheet(
                    restaurant: _selectedRestaurant!,
                    onTap: () =>
                        context.push('/restaurant/${_selectedRestaurant!.id}'),
                    onClose: () =>
                        setState(() => _selectedRestaurant = null),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _LegendItem(color: Colors.green, label: 'Admin Verified'),
          const SizedBox(height: 4),
          _LegendItem(color: Colors.blue, label: 'Community Trusted'),
          const SizedBox(height: 4),
          _LegendItem(color: Colors.orange, label: 'Unverified'),
        ],
      ),
    );
  }

  void _applyMapStyle(GoogleMapController controller) {
    // Custom map style for cleaner look
    controller.setMapStyle('''[
      {"featureType":"poi","elementType":"labels","stylers":[{"visibility":"off"}]},
      {"featureType":"transit","elementType":"labels","stylers":[{"visibility":"off"}]}
    ]''');
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(
                fontFamily: 'Cairo', fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}
