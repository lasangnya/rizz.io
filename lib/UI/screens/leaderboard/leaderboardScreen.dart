import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/UI/widgets/rankIndicatorWidget.dart';

/// LeaderboardScreen displays the ranking of players based on their performance.

class LeaderboardScreen extends StatefulWidget {
  final String roomID;

  const LeaderboardScreen({Key? key, required this.roomID}) : super(key: key);

  @override
  _LeaderboardScreenState createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  late Stream<List<Map<String, dynamic>>> sortedPlayerScoresStream;
  DateTime? lastPressed;

  @override
  void initState() {
    super.initState();
    _fetchAndSortPlayerScores();
  }

  void _fetchAndSortPlayerScores() {
    sortedPlayerScoresStream = FirebaseFirestore.instance
        .collection('rooms')
        .where('id', isEqualTo: widget.roomID) // Use roomID to query the room
        .limit(1)
        .snapshots()
        .asyncMap((querySnapshot) async {
      if (querySnapshot.docs.isNotEmpty) {
        var roomDoc = querySnapshot.docs.first;
        var playersCollection = roomDoc.reference.collection('players');
        var playersSnapshot = await playersCollection.get();
        List<Map<String, dynamic>> playerScores = [];

        // Fetch each player's data using their ID
        for (var playerDoc in playersSnapshot.docs) {
          var playerID = playerDoc.id; // Get the player's ID
          var playerQuerySnapshot = await FirebaseFirestore.instance
              .collection('players')
              .where('id',
                  isEqualTo: playerID) // Query the 'players' collection
              .limit(1)
              .get();

          if (playerQuerySnapshot.docs.isNotEmpty) {
            var playerData = playerQuerySnapshot.docs.first.data();
            playerData['id'] =
                playerID; // Include the player's ID in the data map
            playerScores.add(playerData);
          }
        }

        // Sort the list of player scores based on 'points'
        playerScores
            .sort((a, b) => (b['points'] ?? 0).compareTo(a['points'] ?? 0));

        return playerScores;
      } else {
        return <Map<String, dynamic>>[];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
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
                    child: StreamBuilder<List<Map<String, dynamic>>>(
                      stream: sortedPlayerScoresStream,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const CircularProgressIndicator();
                        }
                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Text('No players found');
                        }

                        // The player data is already sorted by 'points'
                        List<Map<String, dynamic>> sortedPlayerScores =
                            snapshot.data!;

                        return ListView.builder(
                          itemCount: sortedPlayerScores.length,
                          itemBuilder: (context, index) {
                            final playerData = sortedPlayerScores[index];
                            return RankIndicatorWidget(
                              playerID: playerData['id'],
                              points: playerData['points'] ??
                                  '0', // passing points to the rank indicator
                              rejects: playerData['rejects'] ??
                                  '0', // pass points used for rejection here
                            );
                          },
                        );
                      },
                    ),
                  ),
                  // Button to navigate to the next screen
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
                      roomID: widget.roomID,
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
