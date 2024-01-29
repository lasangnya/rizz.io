import 'package:flutter/material.dart';
import 'package:rizz/UI/widgets/profilePictureNameWidget.dart';
import 'package:rizz/UI/widgets/scoreIndicatorWidget.dart';

/// RankIndicatorWidget is used to display a player's name, avatar, and score.
/// It is a combination of profile picture and score indicators for hearts and heartBreaks.
class RankIndicatorWidget extends StatelessWidget {
  // name is the player's name to be displayed.
  final String playerID;
  // hearts is the count of hearts (positive score) a player has earned.
  final int points;
  //get the powerupID
  final String powerup;

  const RankIndicatorWidget({
    Key? key,
    required this.playerID,
    required this.points,
    required this.powerup,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      // This container holds the player's profile picture and score indicators.
      child: Row(
        // Using a Row widget to layout the profile picture and score side by side.
        children: [
          profilePictureName(playerID: playerID),
          // profilePictureName widget displays the player's profile picture and name.
          const SizedBox(width: 16),
          // SizedBox for spacing between the profile picture and score indicators.
          ScoreIndicator(
            hearts: points,
            powerup: powerup,
          ),
          // ScoreIndicator widget displays the player's hearts and heartBreaks scores.
        ],
      ),
    );
  }
}
