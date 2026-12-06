import 'package:flutter/material.dart';
import 'package:csc322_starter_app/models/room_data.dart';
import 'package:csc322_starter_app/widgets/booking/cards.dart';

class ScreenBook extends StatefulWidget {
  const ScreenBook({super.key});

  @override
  State<ScreenBook> createState() => _ScreenBookState();
}

class _ScreenBookState extends State<ScreenBook> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final _navigatorObserver = _RoomsNavigatorObserver(
    onRoomsRouteChanged: _handleRoomsRouteChanged,
  );
  bool _showingRooms = false;
  late DateTime _checkInDate = DateUtils.dateOnly(DateTime.now());
  late DateTime _checkOutDate = _checkInDate.add(const Duration(days: 7));
  int _guests = 2;

  void _handleRoomsRouteChanged(bool showingRooms) {
    if (_showingRooms != showingRooms) {
      setState(() => _showingRooms = showingRooms);
    }
  }

  // Opens a compact native date picker for Check-In
  Future<void> _selectCheckInDate(BuildContext localContext) async {
    final rootContext = Navigator.of(localContext, rootNavigator: true).context;
    final today = DateUtils.dateOnly(DateTime.now());

    final picked = await showDatePicker(
      context: rootContext,
      useRootNavigator: true,
      initialDate: _checkInDate.isBefore(today) ? today : _checkInDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365 * 5)),
    );

    if (picked != null) {
      setState(() {
        _checkInDate = DateUtils.dateOnly(picked);
        // Automatically push check-out forward if it's no longer after check-in
        if (!_checkOutDate.isAfter(_checkInDate)) {
          _checkOutDate = _checkInDate.add(const Duration(days: 1));
        }
      });
    }
  }

  // Opens a compact native date picker for Check-Out
  Future<void> _selectCheckOutDate(BuildContext localContext) async {
    final rootContext = Navigator.of(localContext, rootNavigator: true).context;
    final minCheckOut = _checkInDate.add(const Duration(days: 1));

    final picked = await showDatePicker(
      context: rootContext,
      useRootNavigator: true,
      initialDate: _checkOutDate.isBefore(minCheckOut) ? minCheckOut : _checkOutDate,
      firstDate: minCheckOut,
      lastDate: minCheckOut.add(const Duration(days: 365 * 5)),
    );

    if (picked != null) {
      setState(() {
        _checkOutDate = DateUtils.dateOnly(picked);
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
      enabled: _showingRooms,
      onPop: () => _navigatorKey.currentState?.pop(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(_showingRooms ? 'Room Details' : 'Book Your Stay'),
          leading: _showingRooms
              ? BackButton(onPressed: () => _navigatorKey.currentState?.pop())
              : null,
        ),
        body: Navigator(
          key: _navigatorKey,
          observers: [_navigatorObserver],
          onGenerateRoute: (settings) => MaterialPageRoute<void>(
            settings: settings,
            builder: (routeContext) => Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 190, 198, 162),
                  ),
                  child: Row(
                    children: [
                      _Item(
                        label: 'CHECK-IN',
                        value: _formatDate(_checkInDate),
                        onTap: () => _selectCheckInDate(routeContext),
                      ),
                      const SizedBox(width: 12),
                      _Item(
                        label: 'CHECK-OUT',
                        value: _formatDate(_checkOutDate),
                        onTap: () => _selectCheckOutDate(routeContext),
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
                            child: Cards(room: room),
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
      ),
    );
  }
}

class _RoomsNavigatorObserver extends NavigatorObserver {
  _RoomsNavigatorObserver({required this.onRoomsRouteChanged});

  final ValueChanged<bool> onRoomsRouteChanged;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route is PageRoute<dynamic> && previousRoute != null) {
      onRoomsRouteChanged(true);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (route is PageRoute<dynamic> && previousRoute != null) {
      onRoomsRouteChanged(false);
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
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            alignment: Alignment.centerLeft,
            backgroundColor: Colors.white,
            disabledBackgroundColor: Colors.white,
            foregroundColor: Colors.black87,
            disabledForegroundColor: Colors.black87,
            minimumSize: Size.zero,
            padding: const EdgeInsets.all(12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade300, width: 1),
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
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    color: Colors.grey,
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