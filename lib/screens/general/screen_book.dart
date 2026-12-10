import 'package:flutter/material.dart';
import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:csc322_starter_app/models/room_data.dart';
import 'package:csc322_starter_app/screens/general/screen_checkout.dart';
import 'package:csc322_starter_app/widgets/booking/cards.dart';

class ScreenBook extends StatefulWidget {
  const ScreenBook({super.key, this.onNavigationChanged});

  final void Function(String title, VoidCallback? onBack)? onNavigationChanged;

  @override
  State<ScreenBook> createState() => _ScreenBookState();
}

class _ScreenBookState extends State<ScreenBook> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final _navigatorObserver = _RoomsNavigatorObserver(
    onRoomsRouteChanged: _handleRoomsRouteChanged,
  );
  String? _detailTitle;
  late DateTime _checkInDate = DateUtils.dateOnly(DateTime.now());
  late DateTime _checkOutDate = _checkInDate.add(const Duration(days: 7));
  int _guests = 2;

  void _handleRoomsRouteChanged(String? detailTitle) {
    if (_detailTitle != detailTitle) {
      setState(() => _detailTitle = detailTitle);
    }
    widget.onNavigationChanged?.call(
      detailTitle ?? 'Book Your Stay',
      detailTitle == null ? null : () => _navigatorKey.currentState?.pop(),
    );
  }

  Future<void> _selectStayDates(BuildContext localContext) async {
    final rootContext = Navigator.of(localContext, rootNavigator: true).context;
    final today = DateUtils.dateOnly(DateTime.now());
    final colorScheme = Theme.of(rootContext).colorScheme;
    final picked = await showCalendarDatePicker2Dialog(
      context: rootContext,
      config: CalendarDatePicker2WithActionButtonsConfig(
        calendarType: CalendarDatePicker2Type.range,
        firstDate: today,
        lastDate: today.add(const Duration(days: 365 * 5)),
        currentDate: today,
        rangeBidirectional: false,
        controlsTextStyle: TextStyle(color: colorScheme.onSurface),
        weekdayLabelTextStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        dayTextStyle: TextStyle(color: colorScheme.onSurface, fontSize: 14),
        selectedDayTextStyle: TextStyle(
          color: colorScheme.onPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        selectedRangeDayTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 14,
        ),
        disabledDayTextStyle: TextStyle(
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
          fontSize: 14,
        ),
        todayTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        selectedDayHighlightColor: colorScheme.primary,
        selectedRangeHighlightColor: colorScheme.secondary.withValues(
          alpha: 0.28,
        ),
        cancelButtonTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        okButtonTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        buttonPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      ),
      dialogSize: const Size(325, 410),
      dialogBackgroundColor: colorScheme.surface,
      value: [_checkInDate, _checkOutDate],
    );

    if (picked != null &&
        picked.length >= 2 &&
        picked[0] != null &&
        picked[1] != null &&
        picked[1]!.isAfter(picked[0]!)) {
      setState(() {
        _checkInDate = DateUtils.dateOnly(picked[0]!);
        _checkOutDate = DateUtils.dateOnly(picked[1]!);
      });
    }
  }

  // Opens a compact dialog to pick guest count
  Future<void> _selectGuests(BuildContext localContext) async {
    final rootContext = Navigator.of(localContext, rootNavigator: true).context;
    int tempGuests = _guests;

    await showDialog(
      context: rootContext,
      useRootNavigator: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Select Guests'),
              content: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: tempGuests > 1
                        ? () => setDialogState(() => tempGuests--)
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '$tempGuests',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: tempGuests < 20
                        ? () => setDialogState(() => tempGuests++)
                        : null,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() => _guests = tempGuests);
                    Navigator.of(context).pop();
                  },
                  child: const Text('Done'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    return NavigatorPopHandler<void>(
      enabled: _detailTitle != null,
      onPop: () => _navigatorKey.currentState?.pop(),
      child: Navigator(
        key: _navigatorKey,
        observers: [_navigatorObserver],
        onGenerateRoute: (settings) => MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/book'),
          builder: (routeContext) => Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                color: Theme.of(routeContext)
                    .colorScheme
                    .surfaceContainerHighest,
                child: Row(
                  children: [
                    _Item(
                      label: 'CHECK-IN',
                      value: _formatDate(_checkInDate),
                      onTap: () => _selectStayDates(routeContext),
                    ),
                    const SizedBox(width: 12),
                    _Item(
                      label: 'CHECK-OUT',
                      value: _formatDate(_checkOutDate),
                      onTap: () => _selectStayDates(routeContext),
                    ),
                    const SizedBox(width: 12),
                    _Item(
                      label: 'GUESTS',
                      value: '$_guests',
                      onTap: () => _selectGuests(routeContext),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: FutureBuilder<List<RoomData>>(
                  future: RoomData.fetchAvailableRooms(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return const Center(
                        child: Text('Failed to load available rooms'),
                      );
                    }

                    final rooms = snapshot.data ?? [];

                    if (rooms.isEmpty) {
                      return const Center(
                        child: Text('No available rooms found.'),
                      );
                    }

                    return ListView.builder(
                      itemCount: rooms.length,
                      padding: const EdgeInsets.only(bottom: 20),
                      itemBuilder: (context, index) {
                        final room = rooms[index];
                        return Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Cards(
                            room: room,
                            checkInDate: _checkInDate,
                            checkOutDate: _checkOutDate,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoomsNavigatorObserver extends NavigatorObserver {
  _RoomsNavigatorObserver({required this.onRoomsRouteChanged});

  final ValueChanged<String?> onRoomsRouteChanged;

  String? _titleForRoute(Route<dynamic>? route) {
    switch (route?.settings.name) {
      case '/room':
        return 'Room Details';
      case ScreenCheckout.routeName:
        return 'Checkout';
      default:
        return null;
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route is PageRoute<dynamic>) {
      onRoomsRouteChanged(_titleForRoute(route));
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (route is PageRoute<dynamic>) {
      onRoomsRouteChanged(_titleForRoute(previousRoute));
    }
  }
}

class _Item extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _Item({required this.label, required this.value, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: 0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            alignment: Alignment.centerLeft,
            backgroundColor: colors.surface,
            disabledBackgroundColor: colors.surface,
            foregroundColor: colors.onSurface,
            disabledForegroundColor: colors.onSurface,
            minimumSize: Size.zero,
            padding: const EdgeInsets.all(12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: colors.outlineVariant, width: 1),
            ),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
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
