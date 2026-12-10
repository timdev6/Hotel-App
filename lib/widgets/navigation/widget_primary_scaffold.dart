import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/colors.dart';
import '../../providers/provider_primary_bottom_nav_tab_index.dart';
import '../../providers/provider_user_profile.dart';
import '../../screens/general/screen_book.dart';
import '../../screens/general/screen_dining.dart';
import '../../screens/general/screen_home.dart';
import '../../screens/general/screen_profile.dart';
import 'widget_app_drawer.dart';
import 'widget_primary_app_bar.dart';

class WidgetPrimaryScaffold extends ConsumerStatefulWidget {
  static const routeName = '/home';

  const WidgetPrimaryScaffold({super.key});

  @override
  ConsumerState<WidgetPrimaryScaffold> createState() =>
      _WidgetPrimaryScaffoldState();
}

class _WidgetPrimaryScaffoldState extends ConsumerState<WidgetPrimaryScaffold> {
  int? _activeTabIndex;
  String? _pageTitle;
  VoidCallback? _pageBack;

  void _updatePageNavigation(int tabIndex, String title, VoidCallback? onBack) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _activeTabIndex != tabIndex) return;
      setState(() {
        _pageTitle = title;
        _pageBack = onBack;
      });
    });
  }

  Widget _screenFor(BottomNavSelection selection, int tabIndex) {
    switch (selection) {
      case BottomNavSelection.HOME_SCREEN:
        return ScreenHome();
      case BottomNavSelection.BOOK_SCREEN:
        return ScreenBook(
          onNavigationChanged: (title, onBack) =>
              _updatePageNavigation(tabIndex, title, onBack),
        );
      case BottomNavSelection.DINING_SCREEN:
        return ScreenDining(
          onNavigationChanged: (title, onBack) =>
              _updatePageNavigation(tabIndex, title, onBack),
        );
      case BottomNavSelection.PROFILE_SCREEN:
        return const ScreenProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabIndex = ref.watch(providerPrimaryBottomNavTabIndex);
    if (_activeTabIndex != tabIndex) {
      _activeTabIndex = tabIndex;
      _pageTitle = null;
      _pageBack = null;
    }

    final profile = ref.watch(providerUserProfile).profile;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final avatarGold = isDarkMode ? CustomColors.darkGold : CustomColors.gold;
    final avatarNavy = isDarkMode ? CustomColors.darkNavy : CustomColors.navy;
    final initials =
        '${profile.firstName.isNotEmpty ? profile.firstName[0] : ''}'
                '${profile.lastName.isNotEmpty ? profile.lastName[0] : ''}'
            .toUpperCase();

    return Scaffold(
      appBar: WidgetPrimaryAppBar(
        title: Text(_pageTitle ?? BottomNavSelection.values[tabIndex].label),
        leading: _pageBack == null ? null : BackButton(onPressed: _pageBack),
        actionButtons: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => ref
                  .read(providerPrimaryBottomNavTabIndex.notifier)
                  .selectTab(BottomNavSelection.PROFILE_SCREEN.index),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: avatarGold,
                child: CircleAvatar(
                  radius: 17,
                  backgroundColor: avatarNavy,
                  child: initials.isEmpty
                      ? const Icon(Icons.person, color: Colors.white)
                      : Text(
                          initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: WidgetAppDrawer(),
      body: _screenFor(BottomNavSelection.values[tabIndex], tabIndex),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: tabIndex,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        onTap: (index) => ref
            .read(providerPrimaryBottomNavTabIndex.notifier)
            .selectTab(index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.bed), label: 'Book'),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant),
            label: 'Dining',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
