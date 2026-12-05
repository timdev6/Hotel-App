import 'package:cloud_firestore/cloud_firestore.dart';

class RoomData {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final int beds;
  final int bathrooms;
  final int available;
  final int capacity;

  RoomData({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.beds,
    required this.bathrooms,
    required this.available,
    required this.capacity,
  });

  factory RoomData.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return RoomData(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      imageUrl: data['imageurl'] ?? '',
      beds: data['beds'] ?? 1,
      bathrooms: data['bathrooms'] ?? 1,
      available: data['available'] ?? 0,
      capacity: data['capacity'] ?? 1,
    );
  }

  static Future<List<RoomData>> fetchAvailableRooms() async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('rooms')
          .where('available', isGreaterThan: 0)
          .get();

      return querySnapshot.docs
          .map((doc) => RoomData.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error fetching available rooms: $e');
      return [];
    }
  }
}