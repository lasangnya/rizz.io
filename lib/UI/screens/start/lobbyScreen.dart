import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/UI/screens/chatroom/powerupScreen.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';
import 'package:rizz/UI/stateful_widgets/playerGridItem.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/db/addPlayertoRoom.dart';
import 'package:rxdart/rxdart.dart';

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

  bool isButtonEnabled = false; // Track if the 'Next' button should be enabled

  DateTime? lastPressed;
  Timer? playerIDUpdateTimer;
  RemovePlayerFromRoom removePlayerFromRoom = RemovePlayerFromRoom();

  @override
  void initState() {
    super.initState();
    _fetchPlayerIDs(); // Fetch player IDs when the screen initialize

    roundCommencedListener(widget.roomID).listen((roundCommenced) {
      if (roundCommenced == true) {
        Navigator.pushReplacement(
          // Navigate to the PowerupScreen if roundCommenced is true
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

  // Method to fetch the IDs of the players in the room
  void _fetchPlayerIDs() {
    playerIDsStream = FirebaseFirestore.instance
        .collection('rooms')
        .where('id', isEqualTo: widget.roomID)
        .limit(1)
        .snapshots()
        .asyncMap((snapshot) async {
      if (snapshot.docs.isEmpty) {
        return Stream.value(<String>[]);
      }
      var roomDoc = snapshot.docs.first;
      return roomDoc.reference.collection('players').snapshots();
    }).transform(StreamTransformer.fromHandlers(handleData: (data, sink) {
      (data as Stream<QuerySnapshot>).listen((QuerySnapshot snapshot) {
        sink.add(snapshot.docs.map((doc) => doc.id).toList());
      });
    }));
  }

  @override
  void dispose() {
    // Cancel the timer when the screen is disposed to prevent memory leaks
    playerIDUpdateTimer?.cancel();
    super.dispose();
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
        return snapshot.docs.first.data()['players'] ?? 0;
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
    Future.delayed(const Duration(seconds: 1), () {
      if (countdown > 0) {
        setState(() {
          countdown--;
        });
        startCountdown(); // Recursive call to continue the countdown
      } else {
        setRoundCommencedState(widget.roomID, true);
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
    return WillPopScope(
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
          // Navigate back to the start screen
          removePlayerFromRoom.removePlayerFromRoom(
              roomID: widget.roomID, playerID: widget.playerID);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const startScreen()),
          );
          return false; // Allows the screen to be popped
        }
      },
      child: Scaffold(
        body: StreamBuilder<int>(
          stream: getMaxPlayersStream(widget.roomID),
          builder: (context, maxPlayersSnapshot) {
            if (!maxPlayersSnapshot.hasData) {
              return buildLoadingIndicator();
            }
            int maxPlayers = maxPlayersSnapshot.data!;

            return StreamBuilder<int>(
              stream: getCurrentPlayersStream(widget.roomID),
              builder: (context, currentPlayersSnapshot) {
                if (!currentPlayersSnapshot.hasData) {
                  return buildLoadingIndicator();
                }
                int currentPlayers = currentPlayersSnapshot.data!;
                int remainingPlayers = maxPlayers - currentPlayers;

                if (currentPlayers >= 1) {
                  isButtonEnabled = true; // Enable the 'Next' button
                }

                /*if (remainingPlayers <= 0 && countdown == 5) {
                startCountdown(); // Start countdown when room is full
              }*/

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
                                  return buildLoadingIndicator();
                                }
                                if (snapshot.hasError) {
                                  return Text('Error:${snapshot.error}');
                                }
                                if (!snapshot.hasData ||
                                    snapshot.data!.isEmpty) {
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
                          buttonTemplate(
                            text: "Next",
                            color: const Color(0xFFFFFFFF),
                            textColor: const Color(0xFF445069),
                            onPressed: () {
                              if (isButtonEnabled) {
                                setRoundCommencedState(widget.roomID, true);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PowerupScreen(
                                      playerID: widget.playerID,
                                      roomID: widget.roomID,
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                          const SizedBox(height: 120),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 65,
                      right: 65,
                      bottom: 20,
                      child: RoomCodeWidget(roomID: widget.roomID),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget buildLoadingIndicator() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LinearProgressIndicator(
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
          ),
          const SizedBox(height: 10),
          Text(
            "Waiting for players...",
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  // Stream listen to the round commencement state of the room
  Stream<bool> roundCommencedListener(String roomID) {
    return FirebaseFirestore.instance
        .collection('rooms')
        .where('id', isEqualTo: roomID)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.first.data()['roundCommenced'] ?? false;
      } else {
        return false;
      }
    });
  }

  // method to write commenced state
  void setRoundCommencedState(String roomID, bool state) async {
    // Perform a one-time query to get the document reference
    var querySnapshot = await FirebaseFirestore.instance
        .collection('rooms')
        .where('id', isEqualTo: roomID)
        .limit(1)
        .get();

    // Check if the document exists before trying to update
    if (querySnapshot.docs.isNotEmpty) {
      DocumentReference roomDocRef = querySnapshot.docs.first.reference;
      // Perform the update on the document
      roomDocRef.update({'roundCommenced': state}).then((_) {
        print('Round commenced state set to true');
      }).catchError((error) {
        print('Failed to set round commenced state: $error');
        // Handle the error
        SnackBar(
          content: Text('Failed to set round commenced state: $error'),
        );
      });
    } else {
      print('No such room found to set round commenced state');
      // Handle the situation

      const SnackBar(
        content: Text('No such room found to set round commenced state'),
      );
    }
  }
}
