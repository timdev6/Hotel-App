// -----------------------------------------------------------------------
// Filename: screen_home.dart
// Original Author: Dan Grissom
// Creation Date: 10/31/2024
// Copyright: (c) 2024 CSC322
// Description: This file contains the screen for a dummy home screen
//               history screen.

// -----------------------------------------------------------------------
// Imports
// -----------------------------------------------------------------------

// Flutter imports
import 'dart:async';

// Flutter external package imports
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../db_helpers/firestore_keys.dart';
import '../../providers/provider_primary_bottom_nav_tab_index.dart';
import '../../providers/provider_user_profile.dart';
import 'screen_points.dart';
import 'screen_activity.dart';
import '../../models/weather_data.dart';
import '../../widgets/general/widget_weather_card.dart';
import '../../widgets/booking/points_card.dart';
import '../../theme/colors.dart';

// StateFUL widget which manages state. Simply initializes the state object.
// -----------------------------------------------------------------------
class ScreenHome extends ConsumerStatefulWidget {
  const ScreenHome({super.key});

  static const routeName = '/home';

  @override
  ConsumerState<ScreenHome> createState() => _ScreenHomeState();
}

// The actual STATE which is managed by the above widget.
// -----------------------------------------------------------------------
class _ScreenHomeState extends ConsumerState<ScreenHome> {
  late Future<WeatherData> _weatherFuture;

  @override
  void initState() {
    super.initState();
    _weatherFuture = WeatherData.fetch();
  }

  void _retryWeather() {
    setState(() => _weatherFuture = WeatherData.fetch());
  }

  // The "instance variables" managed in this state
  bool _isInit = true;

  ////////////////////////////////////////////////////////////////
  // Runs the following code once upon initialization
  ////////////////////////////////////////////////////////////////
  @override
  void didChangeDependencies() {
    // If first time running this code, update provider settings
    if (_isInit) {
      _init();
      _isInit = false;
    }
    super.didChangeDependencies();
  }

  ////////////////////////////////////////////////////////////////
  // Initializes state variables and resources
  ////////////////////////////////////////////////////////////////
  Future<void> _init() async {}
  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  //////////////////////////////////////////////////////////////////////////
  // Primary Flutter method overridden which describes the layout and bindings for this widget.
  //////////////////////////////////////////////////////////////////////////
  @override
  Widget build(BuildContext context) {
    // Return the scaffold
    final profile = ref.watch(providerUserProfile).profile;
    final String fullName = '${profile.firstName} ${profile.lastName}';
    final textTheme = Theme.of(context).textTheme;
    final greetingColor = Theme.of(context).brightness == Brightness.dark
        ? CustomColors.darkGold
        : CustomColors.gold;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(),
                style: textTheme.titleLarge?.copyWith(
                  color: greetingColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                fullName,
                style: textTheme.headlineMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          WidgetWeatherCard(
            weatherFuture: _weatherFuture,
            onRetry: _retryWeather,
          ),
          const SizedBox(height: 16),
          PointsCard(
            points: profile.points,
            memberName: fullName,
            actionText: 'View Points >',
            onTap: () => context.push(ScreenPoints.routeName),
          ),

          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => ref
                      .read(providerPrimaryBottomNavTabIndex.notifier)
                      .selectTab(BottomNavSelection.BOOK_SCREEN.index),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      children: [Icon(Icons.bed), Text('Book Room')],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              Expanded(
                child: OutlinedButton(
                  onPressed: () => ref
                      .read(providerPrimaryBottomNavTabIndex.notifier)
                      .selectTab(BottomNavSelection.DINING_SCREEN.index),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      children: [Icon(Icons.restaurant), Text('Dining')],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.push(ScreenActivity.routeName),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      children: [Icon(Icons.calendar_month), Text('My Stays')],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          Text('Upcoming Stay', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          _UpcomingStays(userId: profile.uid),
        ],
      ),
    );
  }
}

class _UpcomingStays extends StatelessWidget {
  const _UpcomingStays({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    if (userId.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: Text('No upcoming stays')),
        ),
      );
    }

    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final staysStream = FirebaseFirestore.instance
        .collection(FS_COL_IC_USER_PROFILES)
        .doc(userId)
        .collection(FS_COL_USER_BOOKINGS)
        .where(
          'checkOutDate',
          isGreaterThanOrEqualTo: Timestamp.fromDate(today),
        )
        .orderBy('checkOutDate')
        .snapshots();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: staysStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('Could not load upcoming stays.')),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final stays = snapshot.data?.docs ?? [];
        if (stays.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No upcoming stays')),
            ),
          );
        }

        return Card(
          child: Column(
            children: [
              for (final stay in stays)
                _UpcomingStayTile(
                  key: ValueKey(stay.id),
                  roomId: stay.data()['roomId'] as String? ?? '',
                  checkInDate: stay.data()['checkInDate'] as Timestamp?,
                  checkOutDate: stay.data()['checkOutDate'] as Timestamp?,
                  today: today,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _UpcomingStayTile extends StatefulWidget {
  const _UpcomingStayTile({
    super.key,
    required this.roomId,
    required this.checkInDate,
    required this.checkOutDate,
    required this.today,
  });

  final String roomId;
  final Timestamp? checkInDate;
  final Timestamp? checkOutDate;
  final DateTime today;

  @override
  State<_UpcomingStayTile> createState() => _UpcomingStayTileState();
}

class _UpcomingStayTileState extends State<_UpcomingStayTile> {
  late Future<String> _roomNameFuture;

  @override
  void initState() {
    super.initState();
    _roomNameFuture = _fetchRoomName();
  }

  @override
  void didUpdateWidget(covariant _UpcomingStayTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.roomId != widget.roomId) {
      _roomNameFuture = _fetchRoomName();
    }
  }

  Future<String> _fetchRoomName() async {
    if (widget.roomId.isEmpty) return 'Room information unavailable';

    final room = await FirebaseFirestore.instance
        .collection('rooms')
        .doc(widget.roomId)
        .get();
    final name = room.data()?['name'];
    return name is String && name.isNotEmpty
        ? name
        : 'Room information unavailable';
  }

  DateTime _calendarDate(Timestamp? timestamp) {
    if (timestamp == null) return widget.today;
    final utcDate = timestamp.toDate().toUtc();
    return DateTime.utc(utcDate.year, utcDate.month, utcDate.day);
  }

  @override
  Widget build(BuildContext context) {
    final checkIn = _calendarDate(widget.checkInDate);
    final checkOut = _calendarDate(widget.checkOutDate);
    final isUpcoming = checkIn.isAfter(widget.today);
    final localCheckIn = DateTime(checkIn.year, checkIn.month, checkIn.day);
    final localCheckOut = DateTime(checkOut.year, checkOut.month, checkOut.day);
    final localizations = MaterialLocalizations.of(context);

    return FutureBuilder<String>(
      future: _roomNameFuture,
      builder: (context, snapshot) => ListTile(
        leading: const Icon(Icons.hotel_outlined),
        title: Text(
          snapshot.hasError
              ? 'Room information unavailable'
              : snapshot.data ?? 'Loading room...',
        ),
        subtitle: Text(
          '${isUpcoming ? 'Upcoming' : 'In progress'} · '
          '${localizations.formatMediumDate(localCheckIn)} – '
          '${localizations.formatMediumDate(localCheckOut)}',
        ),
      ),
    );
  }
}
