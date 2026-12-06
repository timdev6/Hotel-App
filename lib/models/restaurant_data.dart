import 'package:cloud_firestore/cloud_firestore.dart';

class RestaurantData {
  const RestaurantData({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;

  factory RestaurantData.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return RestaurantData(
      id: doc.id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0,
      imageUrl: data['imageurl'] as String? ?? '',
    );
  }

  static Future<List<RestaurantData>> fetchRestaurants() async {
    final querySnapshot = await FirebaseFirestore.instance
        .collection('restaurants')
        .get();

    return querySnapshot.docs.map(RestaurantData.fromFirestore).toList();
  }
}
