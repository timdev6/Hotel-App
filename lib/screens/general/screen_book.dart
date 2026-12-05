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

  void _handleRoomsRouteChanged(bool showingRooms) {
    if (_showingRooms != showingRooms) {
      setState(() => _showingRooms = showingRooms);
    }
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
            builder: (context) => Column(
              children: [
                // Header search parameters bar
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 190, 198, 162),
                  ),
                  child: const Row(
                    children: [
                      _Item(label: 'CHECK-IN', value: '2024-06-10'),
                      SizedBox(width: 12),
                      _Item(label: 'CHECK-OUT', value: '2024-06-17'),
                      SizedBox(width: 12),
                      _Item(label: 'GUESTS', value: '2'),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                
                // Dynamically fetch and list all available rooms
                Expanded(
                  child: FutureBuilder<List<RoomData>>(
                    future: RoomData.fetchAvailableRooms(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return const Center(child: Text('Failed to load available rooms'));
                      }

                      final rooms = snapshot.data ?? [];

                      if (rooms.isEmpty) {
                        return const Center(child: Text('No available rooms found.'));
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
    if (previousRoute != null) {
      onRoomsRouteChanged(true);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute != null) {
      onRoomsRouteChanged(false);
    }
  }
}

class _Item extends StatelessWidget {
  final String label;
  final String value;

  const _Item({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey.shade300,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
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
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}