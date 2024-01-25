import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/chat/chatScreen.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';
import 'package:rizz/db/chatManager.dart';

/// WaitingRoomScreen displays a waiting room for players between rounds.
class WaitingRoomScreen extends StatefulWidget {
  final String roomID; // Room number identifier
  final String playerID; //Identifyer for the player

  const WaitingRoomScreen({
    Key? key,
    required this.roomID,
    required this.playerID,
  }) : super(key: key);

  @override
  _WaitingRoomScreenState createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen> {
  ChatManager chatManager = ChatManager();
  bool allPlayersReady = false;
  DateTime? lastPressed;
  late int roundNumber = 1; //set temperory number for smooth operation
  Timer? playerReadyTimer;
  List<String> globalConnections = [];
  late String receiverID;

  @override
  void initState() {
    super.initState();
    chatManager = ChatManager();
    //Check round number
    getRoundNumberFromRoom('rooms', 'id', widget.roomID, 'roundNumber')
        .then((fetchedRoundNumber) {
      setState(() {
        roundNumber = fetchedRoundNumber;
      });
    });
    playerReadyTimer = Timer.periodic(
        const Duration(seconds: 1), (Timer t) => checkIfAllPlayersDone());
  }

  void checkIfAllPlayersDone() async {
    allPlayersReady = await chatManager.areAllPlayersReady(widget.roomID);
    if (allPlayersReady) {
      dispose();
      globalConnections =
          await chatManager.sortGlobalConnections('rooms', 'id', widget.roomID);
      chatManager.setPlayerConnections(
          roomID: widget.roomID,
          playerID: widget.playerID,
          connections: globalConnections);
    }
  }

  @override
  void dispose() {
    playerReadyTimer?.cancel(); // Cancel the timer
    super.dispose();
  }

  void navigateToChat() async {
    //get the reciever ID and push to chatScreen
    /*receiverID = (await chatManager.getPreferredConnection(
        roomID: widget.roomID, playerID: widget.playerID))!;*/

    // Retrieve the first connection
    late List<String> localConnetions;
    late String senderID;
    late String receiverID;

    chatManager
        .getPlayerConnections(roomID: widget.roomID, playerID: widget.playerID)
        .then((value) async {
      setState(() {
        localConnetions = value;
      });

      String firstConnection = localConnetions.first;

      // Split the connection into senderID and receiverID
      List<String> ids = firstConnection.split('_');
      senderID = ids[0];
      receiverID = ids[1];
    });

    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ChatScreen(
              roomID: widget.roomID,
              senderID: senderID,
              receiverID: receiverID)),
    );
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 60),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFE5E5), Color(0xFFFFFFFF)],
                ),
              ),
              child: allPlayersReady
                  ? Column(
                      children: [
                        // Display the current round number
                        Text(
                          'ROUND $roundNumber',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF445069),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Show a list of players in the waiting room
                        // Display a message while waiting for other players
                        const Text(
                          'Waiting for players...',
                          style: TextStyle(
                            color: Color(0xFF445069),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    )
                  : buildLoadingIndicator(),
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

  Future<int> getRoundNumberFromRoom(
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
}
