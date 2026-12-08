import 'package:flutter_riverpod/flutter_riverpod.dart';

enum BottomNavSelection {
  HOME_SCREEN('Home'),
  BOOK_SCREEN('Book'),
  DINING_SCREEN('Dining'),
  PROFILE_SCREEN('Profile');

  const BottomNavSelection(this.label);

  final String label;
}

class PrimaryBottomNavTabIndex extends Notifier<int> {
  @override
  int build() => 0;

  void selectTab(int index) => state = index;
}

final providerPrimaryBottomNavTabIndex =
    NotifierProvider<PrimaryBottomNavTabIndex, int>(
      PrimaryBottomNavTabIndex.new,
    );
