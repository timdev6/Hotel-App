import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:csc322_starter_app/db_helpers/firestore_keys.dart';
import 'package:csc322_starter_app/models/room_data.dart';
import 'package:csc322_starter_app/providers/provider_primary_bottom_nav_tab_index.dart';
import 'package:csc322_starter_app/widgets/general/widget_confetti_celebration.dart';

class ScreenCheckout extends ConsumerStatefulWidget {
  const ScreenCheckout({
    super.key,
    required this.room,
    required this.nightsStayed,
    required this.subtotal,
    this.onAwardPoints,
  });

  static const routeName = '/checkout';

  final RoomData room;
  final int nightsStayed;
  final double subtotal;
  final Future<void> Function(int points)? onAwardPoints;

  @override
  ConsumerState<ScreenCheckout> createState() => _ScreenCheckoutState();
}

class _ScreenCheckoutState extends ConsumerState<ScreenCheckout> {
  static const _cleaningFee = 50.0;
  static const _taxRate = 0.14;
  static const _tipRate = 0.20;

  bool _includeTip = false;
  bool _isCheckingOut = false;

  double get _tax => _roundToCents((widget.subtotal + _cleaningFee) * _taxRate);

  double get _tip =>
      _includeTip ? _roundToCents(widget.subtotal * _tipRate) : 0;

  double get _total =>
      _roundToCents(widget.subtotal + _cleaningFee + _tax + _tip);

  double _roundToCents(double amount) => (amount * 100).roundToDouble() / 100;

  Future<void> _askAboutTip() async {
    final addTip = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Add an optional tip?'),
        content: Text(
          'Would you like to add a 20% tip of \$${_roundToCents(widget.subtotal * _tipRate).toStringAsFixed(2)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No tip'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Add 20% tip'),
          ),
        ],
      ),
    );

    if (addTip == null || !mounted) return;

    setState(() {
      _includeTip = addTip;
      _isCheckingOut = true;
    });

    final pointsEarned = (widget.subtotal / 10).floor();
    try {
      if (widget.onAwardPoints != null) {
        await widget.onAwardPoints!(pointsEarned);
      } else {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sign in to complete checkout.')),
          );
          return;
        }

        await FirebaseFirestore.instance
            .collection(FS_COL_IC_USER_PROFILES)
            .doc(user.uid)
            .update({FS_KEY_POINTS: FieldValue.increment(pointsEarned)});
      }

      if (!mounted) return;
      var confettiStarted = false;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          if (!confettiStarted) {
            confettiStarted = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (dialogContext.mounted) {
                showConfettiCelebration(
                  dialogContext,
                  duration: const Duration(seconds: 3),
                );
              }
            });
          }

          return AlertDialog(
            title: const Text('Booking confirmed!'),
            content: Text(
              'Your booking has been confirmed. You earned $pointsEarned points.',
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  if (mounted) {
                    ref
                        .read(providerPrimaryBottomNavTabIndex.notifier)
                        .selectTab(BottomNavSelection.HOME_SCREEN.index);
                  }
                },
                child: const Text('Go to Home'),
              ),
            ],
          );
        },
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not award booking points: ${error.message ?? 'Please try again.'}',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isCheckingOut = false);
    }
  }

  Widget _amountRow(String label, double amount, {bool bold = false}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text('\$${amount.toStringAsFixed(2)}', style: style),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              if (widget.room.imageUrl.isNotEmpty)
                Image.network(
                  widget.room.imageUrl,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                )
              else
                const SizedBox(height: 200),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Booking summary',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.room.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text('\$${widget.room.price.toStringAsFixed(2)} / night'),
                    const SizedBox(height: 8),
                    Text('${widget.nightsStayed} nights'),
                    const SizedBox(height: 8),
                    Text(
                      '${widget.room.beds} Beds • ${widget.room.bathrooms} Bathrooms',
                    ),
                    Text('Capacity: ${widget.room.capacity} guests'),
                  ],
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _amountRow('Subtotal', widget.subtotal, bold: true),
                _amountRow('Cleaning fee', _cleaningFee),
                _amountRow('Tax (14%)', _tax),
                if (_includeTip) _amountRow('Tip (20%)', _tip),
                const Divider(),
                _amountRow('Total', _total, bold: true),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isCheckingOut ? null : _askAboutTip,
                    child: Text(
                      _isCheckingOut ? 'Checking out...' : 'checkout',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
