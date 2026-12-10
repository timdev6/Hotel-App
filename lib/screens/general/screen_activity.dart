import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:csc322_starter_app/db_helpers/firestore_keys.dart';

import 'package:csc322_starter_app/providers/provider_user_profile.dart';


//activity screen for hotel app final

class ScreenActivity extends ConsumerWidget {
  const ScreenActivity({super.key});


    static const routeName = '/activity';

  @override
    Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(providerUserProfile).profile.uid;
    if (userId.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Activity')),
        body: const Center(child: Text('No activity yet.')),
      );
       }

    final userRef = FirebaseFirestore.instance
        .collection(FS_COL_IC_USER_PROFILES)
        .doc(userId);

    return Scaffold(
      appBar: AppBar(title: const Text('My Activity')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: userRef.collection(FS_COL_USER_BOOKINGS).snapshots(),
        builder: (context, bookingsSnapshot) {
          if (bookingsSnapshot.hasError) {
            return const Center(child: Text('Could not load your activity.'));
          }
          if (bookingsSnapshot.connectionState == ConnectionState.waiting) {
             return const Center(child: CircularProgressIndicator());
          }

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: userRef.collection(FS_COL_USER_DINING).snapshots(),
            builder: (context, diningSnapshot) {
              if (diningSnapshot.hasError) {
                return const Center(
                  child: Text('Could not load your activity.'),
                );
              }
              if (diningSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
               }

              final activities = [
                for (final booking
                    in bookingsSnapshot.data?.docs ??
                        <QueryDocumentSnapshot<Map<String, dynamic>>>[])
                  _ActivityEntry.fromBooking(booking),
                 for (final reservation
                    in diningSnapshot.data?.docs ??
                        <QueryDocumentSnapshot<Map<String, dynamic>>>[])
                  _ActivityEntry.fromDiningReservation(reservation),
              ]..sort((a, b) => b.sortDate.compareTo(a.sortDate));

              if (activities.isEmpty) {
                return const Center(child: Text('No activity yet.'));
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: activities.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 8),
                itemBuilder: (context, index) => _ActivityTile(
                  key: ValueKey(
                       '${activities[index].kind.name}_${activities[index].id}',
                  ),
                  activity: activities[index],
                ),
                  );
                 },
               );
              },
           ),
        );
  }
}

enum _ActivityKind { roomBooking, diningReservation }

    class _ActivityEntry {
  const _ActivityEntry({
    required this.id,
    required this.kind,
    required this.placeId,
    required this.activityDate,
    required this.sortDate,
     this.checkOutDate,
   });

  final String id;
   final _ActivityKind kind;
   final String placeId;
   final Timestamp activityDate;
   final Timestamp sortDate;
   final Timestamp? checkOutDate;

  factory _ActivityEntry.fromBooking(
    QueryDocumentSnapshot<Map<String, dynamic>> booking,
  ) {
    final data = booking.data();
    final checkIn = data['checkInDate'] as Timestamp? ?? Timestamp(0, 0);

    return _ActivityEntry(
      id: booking.id,
      kind: _ActivityKind.roomBooking,
      placeId: data['roomId'] as String? ?? '',
      activityDate: checkIn,
      checkOutDate: data['checkOutDate'] as Timestamp?,
      sortDate: data['createdAt'] as Timestamp? ?? checkIn,
    );
    }

  factory _ActivityEntry.fromDiningReservation(
    QueryDocumentSnapshot<Map<String, dynamic>> reservation,
    ) {
    final data = reservation.data();
    final reservationDate =
        data['reservationDate'] as Timestamp? ?? Timestamp(0, 0);

    return _ActivityEntry(
      id: reservation.id,
      kind: _ActivityKind.diningReservation,
      placeId: data['restaurantId'] as String? ?? '',
      activityDate: reservationDate,
      sortDate: data['createdAt'] as Timestamp? ?? reservationDate,
    );
    }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({super.key, required this.activity});

  final _ActivityEntry activity;

  DateTime _localDate(Timestamp timestamp) {
    final date = timestamp.toDate().toUtc();
    return DateTime(date.year, date.month, date.day);
  }

  @override
  Widget build(BuildContext context) {
    final isRoomBooking = activity.kind == _ActivityKind.roomBooking;
    final collection = isRoomBooking ? 'rooms' : 'restaurants';
    final placeFuture = activity.placeId.isEmpty
        ? Future<Map<String, dynamic>?>.value(null)
        : FirebaseFirestore.instance
              .collection(collection)
              .doc(activity.placeId)
              .get()
              .then((document) => document.data());

    final localizations = MaterialLocalizations.of(context);
    final activityDate = localizations.formatMediumDate(
      _localDate(activity.activityDate),
    );
    final checkOutDate = activity.checkOutDate;
    final subtitle = isRoomBooking && checkOutDate != null
        ? 'Room booking · $activityDate – '
                  '${localizations.formatMediumDate(_localDate(checkOutDate))}'
           : isRoomBooking
            ? 'Room booking · $activityDate'
            : 'Dining reservation · $activityDate';

    return Card(
          child: FutureBuilder<Map<String, dynamic>?>(
            future: placeFuture,
           builder: (context, snapshot) {
          final placeName = snapshot.hasError
              ? 'Details unavailable'
              : snapshot.data?['name'] as String? ??
                    (snapshot.connectionState == ConnectionState.waiting
                        ? 'Loading...'
                        : 'Details unavailable');

          return ListTile(
              leading: Icon(
              isRoomBooking ? Icons.hotel_outlined : Icons.restaurant_outlined,
            ),
            title: Text(placeName),
            subtitle: Text(subtitle),
          );
        },
      ),
    );
  }
}