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
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../providers/provider_primary_bottom_nav_tab_index.dart';
import '../../providers/provider_user_profile.dart';
import 'screen_points.dart';
import '../../models/weather_data.dart';
import '../../widgets/general/widget_weather_card.dart';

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
    final String firstName = profile.firstName;
    final String fullName = '${profile.firstName} ${profile.lastName}';
    const points = 0;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_greeting()),
                    Text(
                      firstName,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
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
          Card(
            child: InkWell(
              onTap: () => context.push(ScreenPoints.routeName),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(fullName)),
                        const Text('Silver Member'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '$points pts',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const LinearProgressIndicator(value: 0),
                    const SizedBox(height: 8),
                    const Row(
                      children: [
                        Text('5,000 pts to Gold'),
                        Spacer(),

                        Text('View Points >'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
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
                  onPressed: () {},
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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text('No upcoming stays'),
                  TextButton(
                    onPressed: () {},
                    child: const Text('Book a Room'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
