import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/UI/screens/chat/chatScreen.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/UI/stateful_widgets/playerGridItem.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';
import 'package:rizz/UI/widgets/profilePictureNameWidget.dart';
import 'package:rizz/db/addPlayertoRoom.dart';
import 'package:rizz/db/chatManager.dart';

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
  ChatManager chatManager = ChatManager();
  late SetChatState setChatState;
  AddSelectionstoRoom addSelectionstoRoom = AddSelectionstoRoom();
  RemovePlayerFromRoom removePlayerFromRoom = RemovePlayerFromRoom();
  List<String> selectedPlayers = [];

  Stream<List<String>>? playerIDsStream;
  List<String> _connections = [];
  late int roundNumber = 1;

  DateTime? lastPressed;
  late Timer _timer; // Timer for countdown
  int countdown = 15; //max seconds for the count down

  @override
  void initState() {
    super.initState();
    //we can prevent the whole screen getting refreshed when there is a small change
    _fetchPlayerIDs(); //fetch playerID's when initializing the widget

    //get the round number from the room
    getRoomData('rooms', 'id', widget.roomID, 'roundNumber')
        .then((fetchedRoundNumber) {
      setState(() {
        roundNumber = fetchedRoundNumber;
      });
    });

    startCountdown();
    chatManager = ChatManager();
    addSelectionstoRoom = AddSelectionstoRoom();
    removePlayerFromRoom = RemovePlayerFromRoom();

    setChatState = SetChatState();
    setChatState.setChatState(
        roomID: widget.roomID, playerID: widget.playerID, chatState: 'init');
  }

  void startCountdown() {
    // Start a periodic timer that decrements the countdown value
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (countdown == 1) {
        _timer.cancel(); // Cancel timer when countdown reaches 1
        //add end timer state!!
        navigateToNextScreen(); // Navigate to chat screen
      } else {
        setState(() {
          countdown--; // Decrement countdown by one each second
        });
      }
    });
  }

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
  }

  // Function to navigate to waiting room
  void navigateToNextScreen() {
    //setConnectionsFromRef('rooms', 'id', widget.roomID, _connections);
    /*chatManager.setPlayerReadyState(
        roomID: widget.roomID, playerID: widget.playerID, ready: true);*/
    //if player fails to select, game will be over for the player.
    if (selectedPlayers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You failed to select players on time'),
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const startScreen()),
      );
      removePlayerFromRoom.removePlayerFromRoom(
          roomID: widget.roomID, playerID: widget.playerID);
    } else {
      print('ChatScreen Initiate');
      addSelectionstoRoom.addPlayerSelectionToRoom(
          roomID: widget.roomID,
          playerID: widget.playerID,
          selectedPlayers: selectedPlayers,
          roundNumber: roundNumber);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => ChatScreen(
                roomID: widget.roomID,
                senderID: widget.playerID,
                receiverID: selectedPlayers.first)),
      );
    }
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
      if (snapshot.docs.isEmpty) {
        return Stream.value(<String>[]);
      }
      var roomDoc = snapshot.docs.first;
      return roomDoc.reference.collection('players').snapshots();
    }).transform(StreamTransformer.fromHandlers(handleData: (data, sink) {
      (data as Stream<QuerySnapshot>).listen((QuerySnapshot snapshot) {
        var playerIDs = snapshot.docs
            .map((doc) => doc.id)
            .where((id) =>
                id != widget.playerID) // Filter out the current player's ID
            .toList();
        sink.add(playerIDs);
      });
    }));
  }

  @override
  void dispose() {
    _timer.cancel(); // Cancel timer when screen is disposed
    super.dispose();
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
                          return buildLoadingIndicator();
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
                                _setLocalConnections(playerID),
                                _togglePlayerSelection(playerID),
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                  Center(
                    child: Text(
                      'You have $countdown more second(s) to select players you want to chat with',
                      // Countdown display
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

//------------------------------------------------------------------------------
// Before all player's are ready State

// Function to add the player's selected connections to the global list and updating it
Future<void> setConnectionsFromRef(String ref, String field, String value,
    List<String> localConnections) async {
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

//------------------------------------------------------------------------------
// Get initial values from cloud Firestore

// Future function to retrieve the round number -- useful to implement powerups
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
