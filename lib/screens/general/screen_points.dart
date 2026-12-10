import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:csc322_starter_app/db_helpers/firestore_keys.dart';
import 'package:csc322_starter_app/providers/provider_user_profile.dart';

// points screen for hotel app final
// shows points, how to earn points and current status

class ScreenPoints extends ConsumerWidget {
  static const routeName = '/points';

  const ScreenPoints({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(providerUserProfile).profile;
    final points = profile.points;

    //

    return Scaffold(
      appBar: AppBar(title: const Text('Points & Rewards')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.card_giftcard, size: 28),
                      const SizedBox(width: 8),
                      Text(
                        'Silver Member',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '$points points',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(value: 0),
                  const SizedBox(height: 8),
                  Text(
                    '5,000 points to Gold',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Ways to earn', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.hotel_outlined),
                  title: Text('Stay with us'),
                  subtitle: Text('Earn points on eligible hotel stays.'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.restaurant_outlined),
                  title: Text('Dine with us'),
                  subtitle: Text('Earn points on eligible dining.'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Recent activity',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          _RecentActivityCard(userId: profile.uid),
        ],
      ),
    );
  }
}

class _RecentActivityCard extends StatelessWidget {
  const _RecentActivityCard({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    if (userId.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: Text('No recent activity yet.')),
        ),
      );
    }

    final bookingsStream = FirebaseFirestore.instance
        .collection(FS_COL_IC_USER_PROFILES)
        .doc(userId)
        .collection(FS_COL_USER_BOOKINGS)
        .orderBy('checkInDate', descending: true)
        .limit(10)
        .snapshots();

    return Card(
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: bookingsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('Could not load recent activity.')),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final bookings = snapshot.data?.docs ?? [];
          if (bookings.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('No recent activity yet.')),
            );
          }

          return Column(
            children: [
              for (final booking in bookings)
                _RecentBookingTile(
                  key: ValueKey(booking.id),
                  roomId: booking.data()['roomId'] as String? ?? '',
                  subtotal: (booking.data()['price'] as num?)?.toDouble(),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _RecentBookingTile extends StatefulWidget {
  const _RecentBookingTile({
    super.key,
    required this.roomId,
    required this.subtotal,
  });

  final String roomId;
  final double? subtotal;

  @override
  State<_RecentBookingTile> createState() => _RecentBookingTileState();
}

class _RecentBookingTileState extends State<_RecentBookingTile> {
  late Future<String> _roomNameFuture;

  @override
  void initState() {
    super.initState();
    _roomNameFuture = _fetchRoomName();
  }

  @override
  void didUpdateWidget(covariant _RecentBookingTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.roomId != widget.roomId) {
      _roomNameFuture = _fetchRoomName();
    }
  }

  Future<String> _fetchRoomName() async {
    if (widget.roomId.isEmpty) return 'Room name unavailable';

    final room = await FirebaseFirestore.instance
        .collection('rooms')
        .doc(widget.roomId)
        .get();
    final name = room.data()?['name'];
    return name is String && name.isNotEmpty ? name : 'Room name unavailable';
  }

  @override
  Widget build(BuildContext context) {
    final pointsAdded = widget.subtotal == null
        ? null
        : (widget.subtotal! / 10).floor();

    return FutureBuilder<String>(
      future: _roomNameFuture,
      builder: (context, snapshot) {
        return ListTile(
          leading: const Icon(Icons.hotel_outlined),
          title: Text(
            snapshot.hasError
                ? 'Room name unavailable'
                : snapshot.data ?? 'Loading room...',
          ),
          trailing: pointsAdded == null
              ? const Text('Points unavailable')
              : Text('+$pointsAdded points'),
        );
      },
    );
  }
}
