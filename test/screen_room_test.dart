import 'package:csc322_starter_app/models/room_data.dart';
import 'package:csc322_starter_app/screens/general/screen_room.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('room detail shows a book button', (tester) async {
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

    await tester.pumpWidget(
      MaterialApp(
        home: Rooms(
          room: room,
          checkInDate: DateTime(2026, 12, 10),
          checkOutDate: DateTime(2026, 12, 17),
        ),
      ),
    );

    expect(find.text('Book'), findsOneWidget);
  });
}
