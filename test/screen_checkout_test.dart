import 'package:csc322_starter_app/models/room_data.dart';
import 'package:csc322_starter_app/providers/provider_primary_bottom_nav_tab_index.dart';
import 'package:csc322_starter_app/screens/general/screen_checkout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ProviderContainer> _pumpCheckout(
  WidgetTester tester, {
  required Future<void> Function(int points) onAwardPoints,
}) async {
  final room = RoomData(
    id: 'room-1',
    name: 'Garden Suite',
    description: 'A quiet room.',
    price: 180,
    imageUrl: '',
    beds: 1,
    bathrooms: 1,
    available: 2,
    capacity: 2,
  );
  final providerContainer = ProviderContainer();
  providerContainer
      .read(providerPrimaryBottomNavTabIndex.notifier)
      .selectTab(BottomNavSelection.BOOK_SCREEN.index);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: providerContainer,
      child: MaterialApp(
        home: Scaffold(
          body: ScreenCheckout(
            room: room,
            nightsStayed: 3,
            subtotal: 540,
            onAwardPoints: onAwardPoints,
          ),
        ),
      ),
    ),
  );
  return providerContainer;
}

void main() {
  testWidgets('no tip confirms booking and returns to the home tab', (
    tester,
  ) async {
    int? earnedPoints;
    final providerContainer = await _pumpCheckout(
      tester,
      onAwardPoints: (points) async => earnedPoints = points,
    );
    addTearDown(providerContainer.dispose);

    expect(find.text('checkout'), findsOneWidget);
    expect(find.text('3 nights'), findsOneWidget);
    expect(find.text('Subtotal'), findsOneWidget);
    expect(find.text('\$540.00'), findsOneWidget);
    expect(find.text('Cleaning fee'), findsOneWidget);
    expect(find.text('\$50.00'), findsOneWidget);
    expect(find.text('Tax (14%)'), findsOneWidget);
    expect(find.text('\$82.60'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('\$672.60'), findsOneWidget);

    await tester.tap(find.text('checkout'));
    await tester.pump();

    expect(find.text('Add an optional tip?'), findsOneWidget);
    await tester.tap(find.text('No tip'));
    await tester.pumpAndSettle();

    expect(find.text('Booking confirmed!'), findsOneWidget);
    expect(
      find.text('Your booking has been confirmed. You earned 54 points.'),
      findsOneWidget,
    );
    expect(earnedPoints, 54);
    await tester.tap(find.text('Go to Home'));
    await tester.pumpAndSettle();

    expect(
      providerContainer.read(providerPrimaryBottomNavTabIndex),
      BottomNavSelection.HOME_SCREEN.index,
    );
  });

  testWidgets('adding a tip confirms booking with the updated total', (
    tester,
  ) async {
    int? earnedPoints;
    final providerContainer = await _pumpCheckout(
      tester,
      onAwardPoints: (points) async => earnedPoints = points,
    );
    addTearDown(providerContainer.dispose);

    await tester.tap(find.text('checkout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add 20% tip'));
    await tester.pumpAndSettle();

    expect(find.text('Booking confirmed!'), findsOneWidget);
    expect(find.text('Tip (20%)'), findsOneWidget);
    expect(find.text('\$108.00'), findsOneWidget);
    expect(find.text('\$780.60'), findsOneWidget);
    expect(earnedPoints, 54);

    await tester.tap(find.text('Go to Home'));
    await tester.pumpAndSettle();
    expect(
      providerContainer.read(providerPrimaryBottomNavTabIndex),
      BottomNavSelection.HOME_SCREEN.index,
    );
  });
}
