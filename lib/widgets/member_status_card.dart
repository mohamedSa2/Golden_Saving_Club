import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class MemberStatusCard extends StatelessWidget {
  final String name;
  final int index;
  final int currentIndex;
  final VoidCallback? onTap;

  const MemberStatusCard({
    super.key,
    required this.name,
    required this.index,
    required this.currentIndex,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasReceived = index < currentIndex;
    final bool isCurrentTurn = index == currentIndex;

    Color cardColor = AppTheme.unpaidRed;
    Color textColor = Colors.white;
    if (hasReceived) {
      cardColor = AppTheme.paidGreen;
    } else if (isCurrentTurn) {
      cardColor = AppTheme.gold;
      textColor = AppTheme.primaryDark;
    }

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hasReceived
                      ? 'قبض'
                      : isCurrentTurn
                      ? 'عليه الدور'
                      : 'قادم',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.85),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (isCurrentTurn)
            const Positioned(
              top: -10,
              right: 2,
              child: Text(
                '👑',
                style: TextStyle(fontSize: 18),
              ),
            ),
        ],
      ),
    );
  }
}