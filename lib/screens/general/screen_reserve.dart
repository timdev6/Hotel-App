import 'package:flutter/material.dart';
import 'package:csc322_starter_app/models/restaurant_data.dart';

class ScreenReserve extends StatelessWidget {
  const ScreenReserve({super.key, required this.restaurant});

  final RestaurantData restaurant;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        if (restaurant.imageUrl.isNotEmpty)
          Image.network(
            restaurant.imageUrl,
            width: double.infinity,
            height: 240,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const _RestaurantImagePlaceholder(),
          )
        else
          const _RestaurantImagePlaceholder(),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                restaurant.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text('\$${restaurant.price.toStringAsFixed(2)}'),
              const SizedBox(height: 16),
              Text(
                'Description',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                restaurant.description.isEmpty
                    ? 'Description unavailable.'
                    : restaurant.description,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RestaurantImagePlaceholder extends StatelessWidget {
  const _RestaurantImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 240,
      child: ColoredBox(
        color: Colors.black12,
        child: Center(
          child: Icon(Icons.restaurant, color: Colors.black54, size: 40),
        ),
      ),
    );
  }
}
