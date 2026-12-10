import 'package:flutter/material.dart';
import 'package:csc322_starter_app/models/restaurant_data.dart';
import 'package:csc322_starter_app/screens/general/screen_reserve.dart';

class ScreenDining extends StatefulWidget {
  const ScreenDining({super.key});

  @override
  State<ScreenDining> createState() => _ScreenDiningState();
}

class _ScreenDiningState extends State<ScreenDining> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final _navigatorObserver = _RestaurantNavigatorObserver(
    onRestaurantRouteChanged: _handleRestaurantRouteChanged,
  );
  late final Future<List<RestaurantData>> _restaurantsFuture =
      RestaurantData.fetchRestaurants();
  bool _showingRestaurant = false;

  void _handleRestaurantRouteChanged(bool showingRestaurant) {
    if (_showingRestaurant != showingRestaurant) {
      setState(() => _showingRestaurant = showingRestaurant);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NavigatorPopHandler<void>(
      enabled: _showingRestaurant,
      onPop: () => _navigatorKey.currentState?.pop(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _showingRestaurant ? 'Restaurant Details' : 'Reserve a Table',
          ),
          leading: _showingRestaurant
              ? BackButton(onPressed: () => _navigatorKey.currentState?.pop())
              : null,
        ),
        body: Navigator(
          key: _navigatorKey,
          observers: [_navigatorObserver],
          onGenerateRoute: (settings) => MaterialPageRoute<void>(
            settings: settings,
            builder: (routeContext) => _RestaurantList(
              restaurantsFuture: _restaurantsFuture,
              onRestaurantSelected: (restaurant) {
                Navigator.of(routeContext).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => ScreenReserve(restaurant: restaurant),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _RestaurantNavigatorObserver extends NavigatorObserver {
  _RestaurantNavigatorObserver({required this.onRestaurantRouteChanged});

  final ValueChanged<bool> onRestaurantRouteChanged;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route is PageRoute<dynamic> && previousRoute != null) {
      onRestaurantRouteChanged(true);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (route is PageRoute<dynamic> && previousRoute != null) {
      onRestaurantRouteChanged(false);
    }
  }
}

class _RestaurantList extends StatelessWidget {
  const _RestaurantList({
    required this.restaurantsFuture,
    required this.onRestaurantSelected,
  });

  final Future<List<RestaurantData>> restaurantsFuture;
  final ValueChanged<RestaurantData> onRestaurantSelected;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<RestaurantData>>(
      future: restaurantsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(child: Text('Failed to load restaurants'));
        }

        final restaurants = snapshot.data ?? [];
        if (restaurants.isEmpty) {
          return const Center(child: Text('No restaurants found.'));
        }

        return ListView.builder(
          itemCount: restaurants.length,
          padding: const EdgeInsets.only(bottom: 20),
          itemBuilder: (context, index) => _RestaurantCard(
            restaurant: restaurants[index],
            onTap: () => onRestaurantSelected(restaurants[index]),
          ),
        );
      },
    );
  }
}

class _RestaurantCard extends StatelessWidget {
  const _RestaurantCard({required this.restaurant, required this.onTap});

  final RestaurantData restaurant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      height: 300,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Ink(
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 190, 198, 162),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: restaurant.imageUrl.isEmpty
                      ? const _RestaurantImagePlaceholder()
                      : ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8),
                          ),
                          child: Image.network(
                            restaurant.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const _RestaurantImagePlaceholder(),
                          ),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        restaurant.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('\$${restaurant.price.toStringAsFixed(2)}'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RestaurantImagePlaceholder extends StatelessWidget {
  const _RestaurantImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black12,
      child: Center(
        child: Icon(Icons.restaurant, color: Colors.grey.shade700, size: 40),
      ),
    );
  }
}
