import 'package:csc322_starter_app/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('new profiles serialize points as zero', () {
    final profile = UserProfile.empty();

    expect(profile.toJsonForDb()['points'], 0);
  });

  test('profile points are loaded and preserved when serialized', () {
    final profile = UserProfile.defFromJsonDbObject({'points': 42}, 'user-1');

    expect(profile.points, 42);
    expect(profile.toJsonForDb()['points'], 42);
  });
}
