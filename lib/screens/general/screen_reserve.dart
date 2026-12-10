import 'package:flutter/material.dart';
import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:csc322_starter_app/db_helpers/firestore_keys.dart';
import 'package:csc322_starter_app/models/restaurant_data.dart';
import 'package:csc322_starter_app/widgets/general/widget_confetti_celebration.dart';
import 'package:csc322_starter_app/util/message_display/snackbar.dart';

class ScreenReserve extends StatefulWidget {
  const ScreenReserve({super.key, required this.restaurant});

  final RestaurantData restaurant;

  @override
  State<ScreenReserve> createState() => _ScreenReserveState();
}

class _ScreenReserveState extends State<ScreenReserve> {
  late DateTime _reservationDate = DateUtils.dateOnly(DateTime.now());
  bool _isReserving = false;

  Future<void> _reserve() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in to reserve a table.')),
      );
      return;
    }

    final firestore = FirebaseFirestore.instance;
    final userRef = firestore.collection(FS_COL_IC_USER_PROFILES).doc(user.uid);
    final reservationRef = userRef.collection(FS_COL_USER_DINING).doc();
    final reservationDate = DateTime.utc(
      _reservationDate.year,
      _reservationDate.month,
      _reservationDate.day,
    );

    setState(() => _isReserving = true);
    try {
      await firestore.runTransaction<void>((transaction) async {
        final userSnapshot = await transaction.get(userRef);
        final currentPoints =
            (userSnapshot.data()?[FS_KEY_POINTS] as num?)?.toInt() ?? 0;
        if (currentPoints < 100) {
          throw const _InsufficientPointsException();
        }

        transaction.update(userRef, {FS_KEY_POINTS: currentPoints - 100});
        transaction.set(reservationRef, {
          'restaurantId': widget.restaurant.id,
          'reservationDate': Timestamp.fromDate(reservationDate),
          'pointsSpent': 100,
          'createdAt': FieldValue.serverTimestamp(),
        });
      });

      if (!mounted) return;
      showConfettiCelebration(context);
      Snackbar.show(
        SnackbarDisplayType.SB_SUCCESS,
        'Table reserved for 100 points.',
        context,
      );
    } on _InsufficientPointsException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You need 100 points to reserve a table.'),
        ),
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not reserve the table: ${error.message ?? 'Please try again.'}',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isReserving = false);
    }
  }

  Future<void> _selectReservationDate() async {
    final rootContext = Navigator.of(context, rootNavigator: true).context;
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showCalendarDatePicker2Dialog(
      context: rootContext,
      config: CalendarDatePicker2WithActionButtonsConfig(
        calendarType: CalendarDatePicker2Type.single,
        firstDate: today,
        lastDate: today.add(const Duration(days: 365 * 5)),
        currentDate: today,
        selectedDayHighlightColor: Theme.of(rootContext).colorScheme.primary,
      ),
      dialogSize: const Size(325, 410),
      value: [_reservationDate],
    );

    if (picked != null && picked.isNotEmpty && picked.first != null) {
      setState(() {
        _reservationDate = DateUtils.dateOnly(picked.first!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              if (widget.restaurant.imageUrl.isNotEmpty)
                Image.network(
                  widget.restaurant.imageUrl,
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
                      widget.restaurant.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text('\$${widget.restaurant.price.toStringAsFixed(2)}'),
                    const SizedBox(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_month),
                      title: const Text('Reservation date'),
                      subtitle: Text(
                        MaterialLocalizations.of(context)
                            .formatMediumDate(_reservationDate),
                      ),
                      trailing: const Icon(Icons.edit_calendar),
                      onTap: _selectReservationDate,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Description',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.restaurant.description.isEmpty
                          ? 'Description unavailable.'
                          : widget.restaurant.description,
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
                onPressed: _isReserving ? null : _reserve,
                child: Text(
                  _isReserving ? 'Reserving...' : 'Reserve 100 points',
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InsufficientPointsException implements Exception {
  const _InsufficientPointsException();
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
