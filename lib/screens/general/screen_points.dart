import 'package:flutter/material.dart';

// points screen for hotel app final
// shows points, how to earn points and current status

class ScreenPoints extends StatelessWidget {
  static const routeName = '/points';

  const ScreenPoints({super.key});

  @override
  Widget build(BuildContext context) {
    const points = 0;


    //
    
    return Scaffold(
      appBar: AppBar(title: const Text('Points & Rewards')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    
                    children: [
                      const Icon(Icons.card_giftcard, size: 28),
                      const SizedBox(width: 8),
                      Text(
                        'Silver Member',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      ],
                    ),
                  const SizedBox(height: 20),
                  Text(
                    '$points points',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(value: 0),
                  const SizedBox(height: 8),
                  Text(
                    '5,000 points to Gold',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                ),
              ),
          ),
          const SizedBox(height: 24),
          Text('Ways to earn', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.hotel_outlined),
                  title: Text('Stay with us'),
                  subtitle: Text('Earn points on eligible hotel stays.'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.restaurant_outlined),
                  title: Text('Dine with us'),
                  subtitle: Text('Earn points on eligible dining.'),
                ),
                ],
              ),
          ),
          const SizedBox(height: 24),
          Text(
            'Recent activity',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text('Your points activity will appear here.'),
              ),
            ),
          ),
          ],
        ),
      );
    }
}
