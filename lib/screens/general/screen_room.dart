import 'package:flutter/material.dart';
import 'package:csc322_starter_app/models/room_data.dart';

class Rooms extends StatelessWidget {
  const Rooms({super.key, required this.room});

  final RoomData room;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        if (room.imageUrl.isNotEmpty)
          Image.network(
            room.imageUrl,
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
          )
        else
          const SizedBox(height: 200),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(room.name, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('\$${room.price.toStringAsFixed(2)} / night'),
              const SizedBox(height: 8),
              Text('${room.beds} Beds • ${room.bathrooms} Bathrooms'),
              Text('Capacity: ${room.capacity} guests'),
              const SizedBox(height: 16),
              Text(
                'About this room',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                room.description.isEmpty
                    ? 'Description unavailable.'
                    : room.description,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
