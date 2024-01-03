import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/UI/widgets/rankIndicatorWidget.dart';

/// LeaderboardScreen displays the ranking of players based on their performance.

class LeaderboardScreen extends StatelessWidget {
  final String roomID;
  DateTime? lastPressed;

  LeaderboardScreen({
    Key? key,
    required this.roomID,
  }) : super(key: key);

  // This would be replaced with actual player data from your game state or backend
  final List<Map<String, dynamic>> playerScores = [
    {'playerID': 'Candy', 'hearts': 4, 'heartBreaks': 2},
    {'playerID': 'Carl', 'hearts': 2, 'heartBreaks': 0},
    {'playerID': 'Sidney', 'hearts': 5, 'heartBreaks': 0},
    // Add more player data here...
  ];

  @override
  Widget build(BuildContext context) {
    // Sort players based on the number of hearts (indicating their rank)
    playerScores.sort(
        (a, b) => b['hearts'].compareTo(a['hearts'])); // Sort players by hearts

    return WillPopScope(
      //WillPopScope monitors the back button.
      onWillPop: () async {
        final now = DateTime.now();
        const maxDuration = Duration(seconds: 2);
        final isWarning =
            lastPressed == null || now.difference(lastPressed!) > maxDuration;

        if (isWarning) {
          lastPressed = DateTime.now();

          const snackBar = SnackBar(
            content: Text('Press back again to exit the game'),
            duration: maxDuration,
          );

          ScaffoldMessenger.of(context)
            ..removeCurrentSnackBar()
            ..showSnackBar(snackBar);

          return false; // Prevents the screen from being popped
        } else {
          // navigate back to the start screen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const startScreen(),
            ),
          );
          return false; // Allows the screen to be popped
        }
      },

      child: Scaffold(
        body: Stack(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFE5E5), Color(0xFFFFFFFF)],
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'LEADERBOARD',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF445069),
                    ),
                  ),
                  const SizedBox(height: 80),
                  // List of players displayed in a scrollable view
                  Expanded(
                    child: ListView.builder(
                      itemCount: playerScores.length,
                      itemBuilder: (context, index) {
                        final player = playerScores[index];
                        return Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center, // Center horizontally
                          children: [
                            RankIndicatorWidget(
                              playerID: player['playerID'],
                              hearts: player['hearts'],
                              heartBreaks: player['heartBreaks'],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  // Button to navigate to the next screen or round
                  buttonTemplate(
                    text: 'Next',
                    color: const Color(0xFF756AB6),
                    textColor: Colors.white,
                    onPressed: () {
                      // TODO: Handle next button press
                    },
                  ),
                  const SizedBox(height: 30),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: RoomCodeWidget(
                      roomID: roomID, // Replace with actual room code
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
