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
    final isHomeLanding =
        _pageTitle == null && tabIndex == BottomNavSelection.HOME_SCREEN.index;
    final appBarTitle = _pageTitle != null
        ? Text(_pageTitle!)
        : isHomeLanding
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              _StaycationLogo(color: Theme.of(context).colorScheme.secondary),
              const SizedBox(width: 8),
              const Text(
                'Staycation',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 26,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.8,
                  height: 1,
                ),
              ),
            ],
          )
        : Text(BottomNavSelection.values[tabIndex].label);

    return Scaffold(
      appBar: WidgetPrimaryAppBar(
        title: appBarTitle,
        titleSpacing: isHomeLanding ? 8 : null,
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

class _StaycationLogo extends StatelessWidget {
  const _StaycationLogo({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 34,
      child: CustomPaint(painter: _StaycationLogoPainter(color)),
    );
  }
}

class _StaycationLogoPainter extends CustomPainter {
  const _StaycationLogoPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 293, size.height / 358);

    final outlinePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final outline = Path()
      ..moveTo(27, 326)
      ..lineTo(27, 128)
      ..cubicTo(27, 62, 81, 8, 147, 8)
      ..cubicTo(213, 8, 267, 62, 267, 128)
      ..lineTo(267, 326)
      ..close();
    canvas.drawPath(outline, outlinePaint);

    final sun = Path()
      ..moveTo(87, 221)
      ..cubicTo(87, 188, 114, 161, 147, 161)
      ..cubicTo(180, 161, 207, 188, 207, 221)
      ..close();
    canvas.drawPath(sun, Paint()..color = color);

    canvas
      ..drawLine(const Offset(56, 221), const Offset(237, 221), outlinePaint)
      ..drawLine(const Offset(92, 257), const Offset(201, 257), outlinePaint)
      ..drawLine(const Offset(122, 289), const Offset(171, 289), outlinePaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StaycationLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}
