import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';
import 'package:rizz/UI/screens/leaderboard/leaderboardScreen.dart';
import 'package:rizz/UI/widgets/profilePictureNameWidget.dart';

/// WaitingRoomScreen displays a waiting room for players between rounds.
class WaitingRoomScreen extends StatefulWidget {
  final String roomID; // Room number identifier

  const WaitingRoomScreen({
    Key? key,
    required this.roomID,
  }) : super(key: key);

  @override
  _WaitingRoomScreenState createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen> {
  bool allPlayersDone =
      false; // Flag to check if all players have completed the round

  DateTime? lastPressed;
  late int roundNumber = 1; //set temperory number for smooth operation

  @override
  void initState() {
    super.initState();
    checkIfAllPlayersDone(); // Check if all players are done with the round
    //Check round number
    getRoundNumberFromRoom('rooms', 'id', widget.roomID, 'roundNumber')
        .then((fetchedRoundNumber) {
      setState(() {
        roundNumber = fetchedRoundNumber;
      });
    });
  }

  void checkIfAllPlayersDone() {
    // Simulate the process of checking if all players are done
    Future.delayed(Duration(seconds: 5), () {
      setState(() {
        allPlayersDone = true;
      });
      // Navigate to the leaderboard screen if all players are done
      if (allPlayersDone) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LeaderboardScreen(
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
              child: Column(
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
                    'Hang on while the others finish',
                    style: TextStyle(
                      color: Color(0xFF445069),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Room code widget to display the room number
                  RoomCodeWidget(
                    roomID: widget.roomID,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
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
      return roomQuerySnapshot.docs.first.data()?[documentField] ?? 0;
    } else {
      throw Exception('Room not found');
    }
  }
}
