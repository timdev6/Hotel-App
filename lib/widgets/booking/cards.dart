import 'package:flutter/material.dart';
import 'package:csc322_starter_app/models/room_data.dart';
import 'package:csc322_starter_app/screens/general/screen_room.dart';

class Cards extends StatelessWidget {
  const Cards({
    super.key,
    required this.room,
    required this.checkInDate,
    required this.checkOutDate,
  });

  final RoomData room;
  final DateTime checkInDate;
  final DateTime checkOutDate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 300,
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              settings: const RouteSettings(name: '/room'),
              builder: (context) => Rooms(
                room: room,
                checkInDate: checkInDate,
                checkOutDate: checkOutDate,
              ),
            ),
          ),
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Room Image
                Expanded(
                  child: room.imageUrl.isNotEmpty
                      ? ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                          child: Image.network(
                            room.imageUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                // Room Details
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        room.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '\$${room.price.toStringAsFixed(2)} / night',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Text('${room.beds} Beds • ${room.bathrooms} Bathrooms'),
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
