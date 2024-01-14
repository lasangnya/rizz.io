import 'dart:async';
import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/chatroom/chatRoomScreen.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';

/// PowerupScreen displays the power-up options and starts a countdown for chatting.
class PowerupScreen extends StatefulWidget {
  final String playerID; // Name of the player
  final String roomID;

  const PowerupScreen({
    Key? key,
    required this.playerID,
    required this.roomID,
  }) : super(key: key);

  @override
  _PowerupScreenState createState() => _PowerupScreenState();
}

class _PowerupScreenState extends State<PowerupScreen> {
  int countdown = 7; // Countdown time before navigating to chat screen
  late Timer _timer; // Timer for countdown
  DateTime? lastPressed;

  @override
  void initState() {
    super.initState();
    startCountdown(); // Initialize countdown on state creation
  }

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

  void navigateToChatScreen() {
    // Function to navigate to the ChatScreen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ChatRoomScreen(
          playerID: widget.playerID,
          roomID: widget.roomID,
          roundNumber: 1, //TEMPORARY
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer.cancel(); // Cancel timer when screen is disposed
    super.dispose();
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
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 150),
                  const Text(
                    'Petty Lover', // Power-up title
                    style: TextStyle(
                      color: Color(0xFF756AB6),
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'On the last round you can swap love points with the date that rejected you the most', // Power-up description
                    style: TextStyle(
                      color: Color(0xFFE0AED0),
                      fontSize: 28,
                    ),
                  ),
                  const Spacer(), // Pushes the countdown text to the bottom
                  Center(
                    child: Text(
                      'Chatting will start in $countdown seconds', // Countdown display
                      style: const TextStyle(
                        color: Color(0xFF445069),
                        fontSize: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 60), // Space before RoomCodeWidget
                ],
              ),
            ),
            Positioned(
              left: 65,
              right: 65,
              bottom: 20, // Position of RoomCodeWidget
              child: RoomCodeWidget(
                roomID: widget.roomID, // Actual room code to be used
              ),
            ),
          ],
        ),
      ),
    );
  }
}
