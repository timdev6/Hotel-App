import 'package:flutter_riverpod/flutter_riverpod.dart';

class PrimaryBottomNavTabIndex extends Notifier<int> {
  @override
  int build() => 0;

  void selectTab(int index) => state = index;
}

final providerPrimaryBottomNavTabIndex =
    NotifierProvider<PrimaryBottomNavTabIndex, int>(
      PrimaryBottomNavTabIndex.new,
    );
