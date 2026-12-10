import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:csc322_starter_app/models/room_data.dart';
import 'package:csc322_starter_app/db_helpers/firestore_keys.dart';
import 'package:csc322_starter_app/screens/general/screen_checkout.dart';

class Rooms extends StatefulWidget {
  const Rooms({
    super.key,
    required this.room,
    required this.checkInDate,
    required this.checkOutDate,
  });

  final RoomData room;
  final DateTime checkInDate;
  final DateTime checkOutDate;

  @override
  State<Rooms> createState() => _RoomsState();
}

class _RoomsState extends State<Rooms> {
  bool _isBooking = false;

  Future<void> _bookRoom() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in to book a room.')),
      );
      return;
    }

    final checkInDate = _asUtcDate(widget.checkInDate);
    final checkOutDate = _asUtcDate(widget.checkOutDate);
    final nightsStayed = checkOutDate.difference(checkInDate).inDays;
    if (nightsStayed <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a valid check-in and check-out date.')),
      );
      return;
    }

    final subtotal = widget.room.price * nightsStayed;
    setState(() => _isBooking = true);
    try {
      await FirebaseFirestore.instance
          .collection(FS_COL_IC_USER_PROFILES)
          .doc(user.uid)
          .collection(FS_COL_USER_BOOKINGS)
          .add({
            'roomId': widget.room.id,
            'price': subtotal,
            'nightsStayed': nightsStayed,
            'checkInDate': Timestamp.fromDate(checkInDate),
            'checkOutDate': Timestamp.fromDate(checkOutDate),
            'createdAt': FieldValue.serverTimestamp(),
          });

      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: ScreenCheckout.routeName),
          builder: (context) => ScreenCheckout(
            room: widget.room,
            nightsStayed: nightsStayed,
            subtotal: subtotal,
          ),
        ),
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not save your booking: ${error.message ?? 'Please try again.'}',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  DateTime _asUtcDate(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              if (widget.room.imageUrl.isNotEmpty)
                Image.network(
                  widget.room.imageUrl,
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
                    Text(
                      widget.room.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${widget.room.price.toStringAsFixed(2)} / night',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${widget.room.beds} Beds • ${widget.room.bathrooms} Bathrooms',
                    ),
                    Text('Capacity: ${widget.room.capacity} guests'),
                    const SizedBox(height: 16),
                    Text(
                      'About this room',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.room.description.isEmpty
                          ? 'Description unavailable.'
                          : widget.room.description,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isBooking ? null : _bookRoom,
                child: Text(_isBooking ? 'Booking...' : 'Book'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
