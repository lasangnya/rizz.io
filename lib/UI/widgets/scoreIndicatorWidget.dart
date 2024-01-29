import 'package:flutter/material.dart';

/// ScoreIndicator is a widget used to display the score of players in terms of hearts and heartbreaks.
class ScoreIndicator extends StatelessWidget {
  // hearts represents the number of positive scores or points.
  final int hearts;
  final String powerup;

  const ScoreIndicator({
    Key? key,
    required this.hearts,
    required this.powerup,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100, // Fixed width for uniform appearance
      height: 60, // Fixed height to maintain consistent size
      decoration: BoxDecoration(
        color: Colors.white, // Background color of the score indicator
        borderRadius: BorderRadius.circular(30), // Rounded corners
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1), // Light shadow for depth
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 3), // Offset for shadow position
          ),
        ],
      ),
      // Layout for the hearts, heartbreaks, and their respective icons
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Displaying the number of hearts
          Text(
            '$hearts',
            style: const TextStyle(
              color: Color(0xFF445069), // Text color for hearts
              fontSize: 24, // Font size
              fontWeight: FontWeight.bold, // Bold font for emphasis
            ),
          ),
          const SizedBox(
            width: 20,
          ),
          // Heart icon to visually represent positive scores
          Image.asset('lib/assets/images/heart.png', width: 30),
          /*const SizedBox(
            width: 10,
          ),
          Image.asset('lib/assets/images/power.png', width: 30),
          Text(
            powerup,
            style: const TextStyle(
              color: Color(0xFF445069), // Text color for hearts
              fontSize: 14, // Font size
              fontWeight: FontWeight.bold, // Bold font for emphasis
            ),
          ),*/
          // Heartbreak icon to visually represent negative scores
        ],
      ),
    );
  }
}
