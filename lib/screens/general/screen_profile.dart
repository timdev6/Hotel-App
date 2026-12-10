// -----------------------------------------------------------------------
// Filename: screen_profile.dart
// Original Author: Dan Grissom
// Creation Date: 10/31/2024
// Copyright: (c) 2024 CSC322
// Description: This file contains the profile page.

//////////////////////////////////////////////////////////////////////////
// Imports
//////////////////////////////////////////////////////////////////////////

// Flutter imports
import 'dart:async';

// Flutter external package imports
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

// App file relative imports
import '../../db_helpers/firestore_keys.dart';
import '../../providers/provider_auth.dart';
import '../../providers/provider_user_profile.dart';
import '../settings/screen_profile_edit.dart';
import '../settings/screen_settings.dart';
import 'screen_points.dart';
import 'screen_activity.dart';
import '../../widgets/booking/points_card.dart';

//////////////////////////////////////////////////////////////////////////
// StateFUL widget which manages state. Simply initializes the state object.
//////////////////////////////////////////////////////////////////////////
class ScreenProfile extends ConsumerStatefulWidget {
  static const routeName = '/profile';

  const ScreenProfile({super.key});

  @override
  ConsumerState<ScreenProfile> createState() => _ScreenProfileState();
}

//////////////////////////////////////////////////////////////////////////
// The actual STATE which is managed by the above widget.
//////////////////////////////////////////////////////////////////////////
class _ScreenProfileState extends ConsumerState<ScreenProfile> {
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

  @override
  void initState() {
    super.initState();
  }

  ////////////////////////////////////////////////////////////////
  // Initializes state variables and resources
  ////////////////////////////////////////////////////////////////
  Future<void> _init() async {}

  Future<void> _logOut() async {
    try {
      await ref
          .read(providerAuth.notifier)
          .promptAndClearAuthedUserDetailsAndSignout(context);
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.message ?? 'Could not log out. Please try again.',
          ),
        ),
      );
    }
  }

  //////////////////////////////////////////////////////////////////////////
  // Primary Flutter method overridden which describes the layout and bindings for this widget.
  //////////////////////////////////////////////////////////////////////////
  @override
  Widget build(BuildContext context) {
    // Return the scaffold

    final profile = ref.watch(providerUserProfile).profile;
    final String fullName = '${profile.firstName} ${profile.lastName}';

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Center(child: Icon(Icons.account_circle, size: 96)),
          const SizedBox(height: 8),
          Center(
            child: Text(
              fullName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          Center(child: Text(profile.email)),
          const SizedBox(height: 16),
          PointsCard(
            points: profile.points,
            footerText: 'Member Since —',
            onTap: () => context.push(ScreenPoints.routeName),
          ),

          const SizedBox(height: 16),
          _ProfileStats(userId: profile.uid),

          const SizedBox(height: 16),
          const Divider(),

          ListTile(
            leading: const Icon(Icons.calendar_month),
            title: const Text('My Activity'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(ScreenActivity.routeName),
          ),

          ListTile(
            leading: const Icon(Icons.card_giftcard),
            title: const Text('Points & Rewards'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(ScreenPoints.routeName),
          ),

          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Edit Profile'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(ScreenProfileEdit.routeName),
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(ScreenSettings.routeName),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Log Out'),
            onTap: _logOut,
          ),
        ],
      ),
    );
  }
}

class _ProfileStats extends StatelessWidget {
  const _ProfileStats({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    if (userId.isEmpty) return _statsRow('0', '0', '0');

    final userRef = FirebaseFirestore.instance
        .collection(FS_COL_IC_USER_PROFILES)
        .doc(userId);
    final bookingsStream = userRef.collection(FS_COL_USER_BOOKINGS).snapshots();
    final diningStream = userRef.collection(FS_COL_USER_DINING).snapshots();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: bookingsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Could not load stay totals.'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 48,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final bookings = snapshot.data?.docs ?? [];
        final nights = bookings.fold<int>(
          0,
          (total, booking) => total + _nightsForBooking(booking.data()),
        );
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: diningStream,
          builder: (context, diningSnapshot) {
            if (diningSnapshot.hasError) {
              return const Center(
                child: Text('Could not load profile totals.'),
              );
            }

            if (diningSnapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 48,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final reservations = diningSnapshot.data?.docs ?? [];
            return _statsRow(
              '${bookings.length}',
              '$nights',
              '${reservations.length}',
            );
          },
        );
      },
    );
  }

  int _nightsForBooking(Map<String, dynamic> booking) {
    final storedNights = booking['nightsStayed'];
    if (storedNights is num) return storedNights.toInt();

    final checkIn = booking['checkInDate'];
    final checkOut = booking['checkOutDate'];
    if (checkIn is! Timestamp || checkOut is! Timestamp) return 0;

    final checkInUtc = checkIn.toDate().toUtc();
    final checkOutUtc = checkOut.toDate().toUtc();
    final checkInDate = DateTime.utc(
      checkInUtc.year,
      checkInUtc.month,
      checkInUtc.day,
    );
    final checkOutDate = DateTime.utc(
      checkOutUtc.year,
      checkOutUtc.month,
      checkOutUtc.day,
    );
    final nights = checkOutDate.difference(checkInDate).inDays;
    return nights > 0 ? nights : 0;
  }

  Widget _statsRow(String stays, String nights, String dining) {
    return Row(
      children: [
        Expanded(child: Column(children: [Text(stays), const Text('Stays')])),
        Expanded(child: Column(children: [Text(nights), const Text('Nights')])),
        Expanded(child: Column(children: [Text(dining), const Text('Dining')])),
      ],
    );
  }
}
