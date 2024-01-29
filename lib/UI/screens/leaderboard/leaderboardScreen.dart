import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/chatroom/chatRoomScreen.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';
import 'package:rizz/UI/widgets/buttonTemplateNarrow.dart';
import 'package:rizz/UI/widgets/rankIndicatorWidget.dart';
import 'package:rizz/db/addPlayertoRoom.dart';
import 'package:rizz/db/playerDataManager.dart';
import 'package:rizz/db/powerups.dart';

/// LeaderboardScreen displays the ranking of players based on their performance.

class LeaderboardScreen extends StatefulWidget {
  final String roomID;
  final String playerID;
  final int powerupID;
  const LeaderboardScreen({
    Key? key,
    required this.roomID,
    required this.playerID,
    required this.powerupID,
  }) : super(key: key);

  @override
  _LeaderboardScreenState createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  late Stream<List<Map<String, dynamic>>> sortedPlayerScoresStream;
  late UpdateRoundState updateRoundState;
  late CheckRoundUpdatable checkRoundUpdatable;
  RemovePlayerFromRoom removePlayerFromRoom = RemovePlayerFromRoom();

  late SetChatState setChatState;
  DateTime? lastPressed;

  late int roundNumber = 1;
  late bool roundLimitReached;
  late bool roundUpdatable;
  late String powerupTitle;

  @override
  void initState() {
    super.initState();
    _fetchAndSortPlayerScores();

    _initPowerup();

    //get the round number from the room
    getRoomData('rooms', 'id', widget.roomID, 'roundNumber')
        .then((fetchedRoundNumber) {
      setState(() {
        roundNumber = fetchedRoundNumber;
      });
    });

    _isRoundLimitReached(widget.roomID).then((value) {
      setState(() {
        roundLimitReached = value;
      });
    });
    setChatState = SetChatState();
    setChatState.setChatState(
        roomID: widget.roomID, playerID: widget.playerID, chatState: 'close');
    updateRoundState = UpdateRoundState();
    checkRoundUpdatable = CheckRoundUpdatable();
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
          removePlayerFromRoom.removePlayerFromRoom(
              roomID: widget.roomID, playerID: widget.playerID);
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
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFE5E5), Color(0xFFFFFFFF)],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 25),
                  const Text(
                    'LEADERBOARD',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF445069),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'ROUND END',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF445069),
                    ),
                  ),
                  Expanded(
                    child: StreamBuilder<List<Map<String, dynamic>>>(
                      stream: sortedPlayerScoresStream,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return buildLoadingIndicator();
                        }
                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Text('No players found');
                        }

                        List<Map<String, dynamic>> sortedPlayerScores =
                            snapshot.data!;

                        return ListView.builder(
                          itemCount: sortedPlayerScores.length,
                          itemBuilder: (context, index) {
                            final playerData = sortedPlayerScores[index];
                            return SizedBox(
                              height: 130,
                              width: 100,
                              child: RankIndicatorWidget(
                                playerID: playerData['id'],
                                points: playerData['points'] ?? 0,
                                powerup: powerupTitle,
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
                left: 65,
                right: 65,
                bottom: 20,
                child: Column(children: [
                  Text(
                    'Previous players power up ability : $powerupTitle',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF445069),
                    ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      buttonTemplateNarrow(
                        text: "Restart",
                        color: const Color(0xFFFFFFFF),
                        textColor: const Color(0xFF445069),
                        onPressed: () {
                          removePlayerFromRoom.removePlayerFromRoom(
                              roomID: widget.roomID, playerID: widget.playerID);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const startScreen()),
                          );
                        },
                      ),
                      buttonTemplateNarrow(
                        text: "Continue",
                        color: const Color(0xFFAC87C5),
                        textColor: const Color(0xFFFFFFFF),
                        onPressed: () async {
                          try {
                            // Display a loading indicator or disable the button while processing
                            setState(() {
                              buildLoadingIndicator();
                            });

                            // Check if the round is updatable for all players
                            roundUpdatable = await checkRoundUpdatable
                                .isRoundUpdatableForAll(roomID: widget.roomID);

                            // Proceed only if round is updatable and round limit is not reached
                            if (roundUpdatable && !roundLimitReached) {
                              updateRoundNumber(widget.roomID);
                              await updateRoundState.updateRoundState(
                                  roomID: widget.roomID,
                                  playerID: widget.playerID,
                                  roundUpdatable: false);
                              // Navigate to ChatRoomScreen
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatRoomScreen(
                                    playerID: widget.playerID,
                                    roomID: widget.roomID,
                                  ),
                                ),
                              );
                            }
                            if (!roundUpdatable && !roundLimitReached) {
                              // Navigate to ChatRoomScreen
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatRoomScreen(
                                    playerID: widget.playerID,
                                    roomID: widget.roomID,
                                  ),
                                ),
                              );
                            } else if (roundUpdatable && !roundLimitReached) {
                              // Handle the case where round is not updatable or limit is reached
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Round limit reached, please restart'),
                                  duration: const Duration(seconds: 2),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            } else if (!roundUpdatable && !roundLimitReached) {
                              // Handle the case where round is not updatable or limit is reached
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Round limit reached, please restart'),
                                  duration: const Duration(seconds: 2),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            } else {
                              // Handle the case where round is not updatable or limit is reached
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error,please restart'),
                                  duration: const Duration(seconds: 2),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          } catch (e) {
                            // Handle any errors here
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: $e'),
                                duration: const Duration(seconds: 2),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  RoomCodeWidget(roomID: widget.roomID),
                ])),
          ],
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
            "loading...",
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  // Method to update the roundNumber
  void updateRoundNumber(String roomID) async {
    try {
      // Query the rooms collection for a document where 'id' equals roomID
      QuerySnapshot<Map<String, dynamic>> roomQuery = await FirebaseFirestore
          .instance
          .collection('rooms')
          .where('id', isEqualTo: roomID)
          .limit(1)
          .get();

      // Check if the query returns any documents
      if (roomQuery.docs.isNotEmpty) {
        DocumentSnapshot<Map<String, dynamic>> roomDoc = roomQuery.docs.first;
        final int currentRoundNumber = roomDoc.data()?['roundNumber'] ?? 0;

        // Update the round number by incrementing it by 1
        await roomDoc.reference.update({'roundNumber': currentRoundNumber + 1});
      } else {
        print('No room found with id: $roomID');
        throw Exception('Room not found');
      }
    } catch (e) {
      print('Error updating round number: $e');
      throw Exception('Failed to update round number');
    }
  }

  Future<bool> _isRoundLimitReached(String roomID) async {
    try {
      // Retrieve the current round number and max rounds from Firestore
      int currentRound =
          await getRoomData('rooms', 'id', roomID, 'roundNumber');
      int maxRounds = await getRoomData('rooms', 'id', roomID, 'rounds');

      // Check if the current round number has reached or exceeded the max rounds
      return currentRound >= maxRounds;
    } catch (e) {
      print('Error checking round limit: $e');
      throw Exception('Failed to check round limit');
    }
  }

  // Future function to retrieve the round number -- useful to implement powerups
  //also used to retrieve countdown
  Future<int> getRoomData(
      String ref, String field, String value, String documentField) async {
    var roomQuerySnapshot = await FirebaseFirestore.instance
        .collection(ref)
        .where(field, isEqualTo: value)
        .limit(1)
        .get();

    if (roomQuerySnapshot.docs.isNotEmpty) {
      return roomQuerySnapshot.docs.first.data()[documentField] ?? 0;
    } else {
      throw Exception('Room not found');
    }
  }

  Future<int> getPowerupIDfromPlayer(
      String ref, String field, String value, String documentField) async {
    var roomQuerySnapshot = await FirebaseFirestore.instance
        .collection(ref)
        .where(field, isEqualTo: value)
        .limit(1)
        .get();

    if (roomQuerySnapshot.docs.isNotEmpty) {
      return roomQuerySnapshot.docs.first.data()[documentField] ?? 0;
    } else {
      throw Exception('Player not found');
    }
  }

  void _initPowerup() {
    switch (widget.powerupID) {
      case 1:
        powerupTitle = "The Psychic";
        break;

      case 2:
        powerupTitle = "The Reckless Lover";
        break;

      case 3:
        powerupTitle = "The Heartwrencher";
        break;

      case 4:
        powerupTitle = "The Solitary Charmer";
        break;

      default:
        powerupTitle = "N/A";
    }
  }
}
