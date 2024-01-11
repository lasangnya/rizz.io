import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/UI/screens/chatroom/powerupScreen.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';
import 'package:rizz/UI/stateful_widgets/playerGridItem.dart';

class LobbyScreen extends StatefulWidget {
  final String roomID;
  final String playerID;

  const LobbyScreen({Key? key, required this.playerID, required this.roomID})
      : super(key: key);

  @override
  _LobbyScreenState createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  Stream<List<String>>? playerIDsStream;
  int countdown = 5; // Initial countdown value for when the room is full

  @override
  void initState() {
    super.initState();
    _fetchPlayerIDs(); // Fetch player IDs when the screen initializes
  }

  // Method to fetch the IDs of the players in the room
  void _fetchPlayerIDs() {
    playerIDsStream = FirebaseFirestore.instance
        .collection('rooms')
        .where('id', isEqualTo: widget.roomID)
        .limit(1)
        .snapshots()
        .asyncMap((snapshot) async {
      if (snapshot.docs.isEmpty) return <String>[];
      var roomDoc = snapshot.docs.first;
      var playersSnapshot = await roomDoc.reference.collection('players').get();
      return playersSnapshot.docs.map((doc) => doc.id).toList();
    });
  }

  // Stream to get the maximum allowed players for the room
  Stream<int> getMaxPlayersStream(String roomID) {
    return FirebaseFirestore.instance
        .collection('rooms')
        .where('id', isEqualTo: roomID)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.first.data()?['players'] ?? 0;
      } else {
        return 0;
      }
    });
  }

  // Stream to get the current number of players in the room
  Stream<int> getCurrentPlayersStream(String roomID) {
    return FirebaseFirestore.instance
        .collection('rooms')
        .where('id', isEqualTo: roomID)
        .limit(1)
        .snapshots()
        .asyncMap((snapshot) async {
      if (snapshot.docs.isNotEmpty) {
        var playersSnapshot =
            await snapshot.docs.first.reference.collection('players').get();
        return playersSnapshot.docs.length;
      } else {
        return 0;
      }
    });
  }

  // Method to start a countdown timer
  void startCountdown() {
    Future.delayed(Duration(seconds: 1), () {
      if (countdown > 0) {
        setState(() {
          countdown--;
        });
        startCountdown(); // Recursive call to continue the countdown
      } else {
        Navigator.pushReplacement(
          // Navigate to the PowerupScreen after countdown
          context,
          MaterialPageRoute(
            builder: (context) => PowerupScreen(
              playerID: widget.playerID,
              roomID: widget.roomID,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<int>(
        stream: getMaxPlayersStream(widget.roomID),
        builder: (context, maxPlayersSnapshot) {
          if (!maxPlayersSnapshot.hasData) {
            return const CircularProgressIndicator();
          }
          int maxPlayers = maxPlayersSnapshot.data!;

          return StreamBuilder<int>(
            stream: getCurrentPlayersStream(widget.roomID),
            builder: (context, currentPlayersSnapshot) {
              if (!currentPlayersSnapshot.hasData) {
                return const CircularProgressIndicator();
              }
              int currentPlayers = currentPlayersSnapshot.data!;
              int remainingPlayers = maxPlayers - currentPlayers;

              if (remainingPlayers <= 0 && countdown == 5) {
                startCountdown(); // Start countdown when room is full
              }

              return Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFE5E5), Color(0xFFFFFFFF)],
                      ),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 40),
                        const Text(
                          "Game Lobby",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24.0,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF445069),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Waiting for $remainingPlayers more player(s) to join",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.normal,
                            color: Color(0xFF445069),
                          ),
                        ),
                        const SizedBox(height: 40),
                        Expanded(
                          child: StreamBuilder<List<String>>(
                            stream: playerIDsStream,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const CircularProgressIndicator();
                              }
                              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                                return const Text(
                                    'Waiting for players to join...');
                              }
                              List<String> playerIDs = snapshot.data!;
                              return GridView.builder(
                                padding: const EdgeInsets.all(6.0),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  childAspectRatio: 3 / 3,
                                  crossAxisSpacing: 0,
                                  mainAxisSpacing: 0,
                                ),
                                itemCount: playerIDs.length,
                                itemBuilder: (context, index) {
                                  final playerID = playerIDs[index];
                                  return PlayerGridItem(
                                    playerID: playerID,
                                    isSelected: false,
                                    onTap: () {},
                                  );
                                },
                              );
                            },
                          ),
                        ),
                        remainingPlayers <= 0
                            ? Text(
                                "Game will start in $countdown seconds",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.normal,
                                  color: Color(0xFF445069),
                                ),
                              )
                            : Container(),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 30,
                    right: 30,
                    bottom: 20,
                    child: RoomCodeWidget(roomID: widget.roomID),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
