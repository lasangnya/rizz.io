import 'package:flutter/material.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/UI/widgets/rankIndicatorWidget.dart';

/// LeaderboardScreen displays the ranking of players based on their performance.

class LeaderboardScreen extends StatelessWidget {
  LeaderboardScreen({Key? key}) : super(key: key);

  // This would be replaced with actual player data from your game state or backend
  final List<Map<String, dynamic>> players = [
    {'name': 'Candy', 'hearts': 4, 'heartBreaks': 2},
    {'name': 'Carl', 'hearts': 2, 'heartBreaks': 0},
    {'name': 'Sidney', 'hearts': 5, 'heartBreaks': 0},
    // Add more player data here...
  ];

  @override
  Widget build(BuildContext context) {
    // Sort players based on the number of hearts (indicating their rank)
    players.sort(
        (a, b) => b['hearts'].compareTo(a['hearts'])); // Sort players by hearts

    return Scaffold(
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
                    itemCount: players.length,
                    itemBuilder: (context, index) {
                      final player = players[index];
                      return Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center, // Center horizontally
                        children: [
                          RankIndicatorWidget(
                            playerID: player['name'],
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
                const Align(
                  alignment: Alignment.bottomCenter,
                  child: RoomCodeWidget(
                    roomCode: 'Xd4W3r', // Replace with actual room code
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
