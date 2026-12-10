import 'package:flutter/material.dart';

class PointsCard extends StatelessWidget {
  const PointsCard({
    super.key,
    required this.points,
    this.memberName,
    this.footerText = '5,000 pts to Gold',
    this.actionText,
    this.onTap,
  });

  final int points;
  final String? memberName;
  final String footerText;
  final String? actionText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (memberName != null)
                Row(
                  children: [
                    Expanded(child: Text(memberName!)),
                    const Text('Silver Member'),
                  ],
                )
              else
                const Text('Silver Member'),
              const SizedBox(height: 16),
              Text(
                '$points pts',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const LinearProgressIndicator(value: 0),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(footerText),
                  if (actionText != null) ...[
                    const Spacer(),
                    Text(actionText!),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}