import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/UI/screens/chat/chatScreen.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/UI/stateful_widgets/playerGridItem.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/UI/widgets/profilePictureNameWidget.dart';
import 'package:rizz/db/addPlayertoRoom.dart';

class ChatRoomScreen extends StatefulWidget {
  final String roomID;
  final String playerID;

  const ChatRoomScreen({
    Key? key,
    required this.playerID,
    required this.roomID,
  }) : super(key: key);

  @override
  _ChatRoomScreenState createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final AddSelectionstoRoom _addSelectionstoRoom =
      AddSelectionstoRoom(); // Instantiate AddPlayertoRoom

  List<String> selectedPlayers = [];

  late String _documentID;
  late List<String> _playerIDs;
  late List<String> _connections;

  late List<String> _playerNames;
  int roundNumber = 1;

  DateTime? lastPressed;
  late Timer _timer; // Timer for countdown

  bool _isLoading = true;

  int countdown = 10; //max seconds for the count down

  @override
  void initState() {
    super.initState();
    //we can prevent the whole screen getting refreshed when there is a small change
    _fetchPlayerIDs(); //fetch playerID's when initializing the widget

    startCountdown();

    // Initialize your future variables in initState

    // Get information about the chat room
    getFutureDocumentSnapshotFromRef('rooms', 'id', widget.roomID)
        .then((value) {
      setState(() {
        DocumentSnapshot<Map<String, dynamic>> documentSnapshot = value;
        _documentID = documentSnapshot.id;

        // Get information about the players IDs
        getPlayerIDsFromRef('rooms', _documentID, 'players', 'playerID')
            .then((playerIDs) {
          _playerIDs = playerIDs;
          _playerIDs.remove(widget.playerID);
        });
      });
    });

    getConnectionsFromRef("rooms", "id", widget.roomID).then((value) {
      setState(() {
        _connections = value;
        if (kDebugMode) {
          print(_connections);
        }
      });
    });


    getRoundNumberFromRoom('rooms', 'id', widget.roomID, 'roundNumber')
        .then((fetchedRoundNumber) {
      setState(() {
        roundNumber = fetchedRoundNumber;
      });
    });
  }


  Stream<List<String>>? playerIDsStream;

  void startCountdown() {
    // Start a periodic timer that decrements the countdown value
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (countdown == 1) {
        _timer.cancel(); // Cancel timer when countdown reaches 1
        navigateToChatScreen(); // Navigate to chat screen
      } else {
        setState(() {
          countdown--; // Decrement countdown by one each second
        });
      }
    });
  }

//adding init funtion to load information at the start,

  void _togglePlayerSelection(String playerID) {
    setState(() {
      if (selectedPlayers.contains(playerID)) {
        selectedPlayers.remove(playerID);
      } else {
        selectedPlayers.add(playerID);
      }
    });
  }


  void _setLocalConnections(String targetID) {
    String connectionID = '${widget.playerID}_$targetID';
    setState(() {
      if (_connections.contains(connectionID)) {
        _connections.remove(connectionID);
      } else {
        _connections.add(connectionID);
      }
    });
  void navigateToChatScreen() {
    // Function to navigate to the ChatScreen
    if (selectedPlayers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select at least 1 player to proceed'),
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      _addSelectionstoRoom.addPlayerSelectionToRoom(
          roomID: widget.roomID,
          playerID: widget.playerID,
          selectedPlayers: selectedPlayers,
          roundNumber: roundNumber);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatScreen(
            roomID: widget.roomID,
            senderID: widget.playerID,
            receiverID: selectedPlayers.first,
          ),
        ),
      );
    }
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
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const startScreen()),
          );
          return false; // Allows the screen to be popped
        }
      },
      child: Scaffold(
        body: Stack(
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
                  const SizedBox(height: 20),
                  profilePictureName(playerID: widget.playerID),
                  const SizedBox(height: 20),
                  Text(
                    "ROUND $roundNumber",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF445069),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Please select a player to start the round",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.normal,
                        color: Color(0xFF445069)),
                  ),
                  const SizedBox(height: 30),
                  Expanded(
                    child: StreamBuilder<List<String>>(
                      stream: playerIDsStream, // Your stream of player IDs
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const CircularProgressIndicator();
                        }
                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Text('No players found');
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
                            final isSelected =
                                selectedPlayers.contains(playerID);
                            return PlayerGridItem(
                              playerID: playerID,
                              isSelected: isSelected,
                              onTap: () => {
                                _togglePlayerSelection(playerID),
                                _setLocalConnections(playerID),
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                  Center(
                    child: Text(
                      'You have $countdown more second(s) to select players you want to chat with', // Countdown display
                      style: const TextStyle(
                        color: Color(0xFF445069),
                        fontSize: 12.0,
                      ),
                    ),
                  ),
                  /* buttonTemplate(
                    text: 'Next',
                    color: const Color(0xFF756AB6),
                    textColor: Colors.white,
                    onPressed: () async {
                      if (selectedPlayers.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content:
                                Text('Select at least 1 player to proceed'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      } else {
                        await setConnectionsFromRef('rooms', 'id', widget.roomID, _connections);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatScreen(
                              roomID: widget.roomID,
                              senderID: widget.playerID,
                              receiverID: selectedPlayers.first,
                            ),
                          ),
                        );
                      }
                    },
                  ),*/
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
        ),
      ),
    );
  }

  Stream<QuerySnapshot> getPlayers(String documentID) {
    return FirebaseFirestore.instance
        .collection('rooms')
        .doc(documentID)
        .collection('players')
        .snapshots();
  }

  Future<DocumentSnapshot<Map<String, dynamic>>>
      getFutureDocumentSnapshotFromRef(
          String ref, String field, String value) async {
    CollectionReference<Map<String, dynamic>> collectionRef =
        FirebaseFirestore.instance.collection(ref);

    QuerySnapshot<Map<String, dynamic>> querySnapshot =
        await collectionRef.where(field, isEqualTo: value).get();

    return querySnapshot.docs.first;
  }

  Future<List<String>> getPlayerIDsFromRef(
      String ref, String documentID, String subRef, String field) async {
    CollectionReference<Map<String, dynamic>> collectionRef = FirebaseFirestore
        .instance
        .collection(ref)
        .doc(documentID)
        .collection(subRef);

    QuerySnapshot<Map<String, dynamic>> querySnapshot =
        await collectionRef.get();

    List<String> playerIDs = [];

    for (DocumentSnapshot<Map<String, dynamic>> documentSnapshot
        in querySnapshot.docs) {
      String playerID = documentSnapshot.data()?[field] ?? '';
      playerIDs.add(playerID);
    }

    return playerIDs;
  }

  Future<String> getPlayerNameFromRef(
      String ref, String field, String value) async {
    CollectionReference<Map<String, dynamic>> collectionRef =
        FirebaseFirestore.instance.collection(ref);

    QuerySnapshot<Map<String, dynamic>> querySnapshot =
        await collectionRef.where(field, isEqualTo: value).get();

    DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
        querySnapshot.docs.first;

    String playerName = documentSnapshot.data()?['name'] ?? '';

    return playerName;
  }

  //method to fetch players currently in the room
  //used stream to update realtime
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
      return playersSnapshot.docs
          .map((doc) => doc.id)
          .where((id) =>
              id != widget.playerID) //exclude the current player from the list
          .toList();
    });
  }

  // Future function to retrieve the round number -- useful to implement powerups
  Future<int> getRoundNumberFromRoom(
      String ref, String field, String value, String documentField) async {
    var roomQuerySnapshot = await FirebaseFirestore.instance
        .collection(ref)
        .where(field, isEqualTo: value)
        .limit(1)
        .get();

    if (roomQuerySnapshot.docs.isNotEmpty) {
      return roomQuerySnapshot.docs.first.data()?[documentField] ?? 0;
    } else {
      throw Exception('Room not found');
    }
  }
}


Future<List<String>> getConnectionsFromRef(
    String ref, String field, String value) async {
  CollectionReference<Map<String, dynamic>> collectionRef =
  FirebaseFirestore.instance.collection(ref);

  QuerySnapshot<Map<String, dynamic>> querySnapshot =
  await collectionRef.where(field, isEqualTo: value).get();

  DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
      querySnapshot.docs.first;

  List<dynamic> connectionsData = documentSnapshot.data()?['connections'] ?? [];
  List<String> connections = List<String>.from(connectionsData);

  return connections;
}

//------------------------------------------------------------------------------
// Before all player's are ready State

// Function to add the player's selected connections to the global list and updating it
Future<void> setConnectionsFromRef(String ref, String field, String value, List<String> localConnections) async {
  CollectionReference<Map<String, dynamic>> collectionRef =
  FirebaseFirestore.instance.collection(ref);

  QuerySnapshot<Map<String, dynamic>> querySnapshot =
  await collectionRef.where(field, isEqualTo: value).get();

  DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
      querySnapshot.docs.first;

  //Retrieve the global set and the local connections to it
  List<dynamic> connectionsData = documentSnapshot.data()?['connections'] ?? [];
  List<String> globalConnections = List<String>.from(connectionsData);
  globalConnections.addAll(localConnections);
  // Update the connections field with the global connections
  await documentSnapshot.reference.update({'connections': globalConnections});
}




// Function to set the player's ready state
Future<void> setPlayerReadyState({
  required String roomID,
  required String playerID,
}) async {
  try {
    // Query to find the room document by 'id'
    QuerySnapshot roomQuery = await FirebaseFirestore.instance
        .collection('rooms')
        .where('id', isEqualTo: roomID)
        .limit(1)
        .get();

    if (roomQuery.docs.isNotEmpty) {
      DocumentReference roomDocRef = roomQuery.docs.first.reference;
      CollectionReference playersRef = roomDocRef.collection('players');

      // Set the Ready State for the player
      await playersRef.doc(playerID).update({
        'ready': true,
      });
    } else {
      // If the room with the given 'id' does not exist, log an error
      if (kDebugMode) {
        print('No room found with id: $roomID');
      }
    }
  } catch (e) {
    // If there's an error during the operation, log it
    if (kDebugMode) {
      print('Error setting player Ready State: $e');
    }
  }
}


//------------------------------------------------------------------------------
// Check and Sort State



// Function to check if all players in the room are ready
Future<bool> areAllPlayersReady(String roomID) async {
  try {
    // Query to find the room document by 'id'
    QuerySnapshot roomQuery = await FirebaseFirestore.instance
        .collection('rooms')
        .where('id', isEqualTo: roomID)
        .limit(1)
        .get();

    if (roomQuery.docs.isNotEmpty) {
      DocumentReference roomDocRef = roomQuery.docs.first.reference;
      QuerySnapshot playersQuery = await roomDocRef
          .collection('players')
          .where('ready', isEqualTo: false)
          .limit(1)
          .get();

      // If there are no players with 'ready' set to false, all players are ready
      return playersQuery.docs.isEmpty;
    } else {
      // If the room with the given 'id' does not exist, log an error
      if (kDebugMode) {
        print('No room found with id: $roomID');
      }
      return false;
    }
  } catch (e) {
    // If there's an error during the operation, log it and return false
    if (kDebugMode) {
      print('Error checking player readiness: $e');
    }
    return false;
  }
}


// Function to check if all players in the room are ready
Future<void> sortGlobalConnections(String ref, String field, String value) async {
CollectionReference<Map<String, dynamic>> collectionRef =
FirebaseFirestore.instance.collection(ref);

QuerySnapshot<Map<String, dynamic>> querySnapshot =
await collectionRef.where(field, isEqualTo: value).get();

DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
querySnapshot.docs.first;

//Retrieve the global set and the local connections to it
List<dynamic> connectionsData = documentSnapshot.data()?['connections'] ?? [];
List<String> globalConnections = List<String>.from(connectionsData);

globalConnections = sortConnectionsByPlayerAppearances(globalConnections);
//sortGlobal
// Update the connections field with the global connections
await documentSnapshot.reference.update({'connections': globalConnections});
}


// Count the number of appearances for each player ID in the given connections
Map<String, int> countPlayerAppearances(List<String> globalConnections) {
  // Initialize an empty map to store player appearances
  Map<String, int> playerAppearances = {};

  // Iterate through each connection in the globalConnections list
  for (String connection in globalConnections) {
    // Split the connection string into individual player IDs
    List<String> players = connection.split('_');

    // Increment the count for each player ID in the connection
    for (String player in players) {
      if (playerAppearances.containsKey(player)) {
        playerAppearances[player] = playerAppearances[player]! + 1;
      } else {
        playerAppearances[player] = 1;
      }
    }
  }

  // Return the map containing player IDs and their respective appearance counts
  return playerAppearances;
}

// Sort the globalConnections list based on player appearances
List<String> sortConnectionsByPlayerAppearances(List<String> globalConnections) {
  // Get the player appearances map using the countPlayerAppearances method
  Map<String, int> playerAppearances = countPlayerAppearances(globalConnections);

  // Sort the globalConnections list based on player appearances
  globalConnections.sort((a, b) {
    int appearancesA = a.split('_').fold(0, (sum, player) => sum + playerAppearances[player]!);
    int appearancesB = b.split('_').fold(0, (sum, player) => sum + playerAppearances[player]!);
    return appearancesB.compareTo(appearancesA);
  });

  return globalConnections;
}


//------------------------------------------------------------------------------
// after all player's are ready State


// Function to set the list of string connections for the player from the global list
Future<void> setPlayerConnections({
  required String roomID,
  required String playerID,
  required List<String> connections,
}) async {
  try {
    // Query to find the room document by 'id'
    QuerySnapshot roomQuery = await FirebaseFirestore.instance
        .collection('rooms')
        .where('id', isEqualTo: roomID)
        .limit(1)
        .get();

    if (roomQuery.docs.isNotEmpty) {
      DocumentReference roomDocRef = roomQuery.docs.first.reference;
      CollectionReference playersRef = roomDocRef.collection('players');

      // Filter connections to include only strings containing the player's ID
      List<String> localConnections =
      connections.where((connection) => connection.contains(playerID)).toList();

      // Set the list of filtered connections for the player
      await playersRef.doc(playerID).update({
        'connections': localConnections,
      });
    } else {
      // If the room with the given 'id' does not exist, log an error
      if (kDebugMode) {
        print('No room found with id: $roomID');
      }
    }
  } catch (e) {
    // If there's an error during the operation, log it
    if (kDebugMode) {
      print('Error setting player connections: $e');
    }
  }
}















