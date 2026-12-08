import 'package:flutter/material.dart';
import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:csc322_starter_app/models/restaurant_data.dart';

class ScreenReserve extends StatefulWidget {
  const ScreenReserve({super.key, required this.restaurant});

  final RestaurantData restaurant;

  @override
  State<ScreenReserve> createState() => _ScreenReserveState();
}

class _ScreenReserveState extends State<ScreenReserve> {
  late DateTime _reservationDate = DateUtils.dateOnly(DateTime.now());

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
    return ListView(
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
