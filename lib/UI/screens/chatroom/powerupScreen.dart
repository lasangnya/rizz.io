import 'dart:async';
import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/chatroom/chatRoomScreen.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';

/// PowerupScreen displays the power-up options and starts a countdown for chatting.
class PowerupScreen extends StatefulWidget {
  final String playerName; // Name of the player
  final String avatarID; // Avatar ID of the player

  const PowerupScreen({
    Key? key,
    required this.playerName,
    required this.avatarID,
  }) : super(key: key);

  @override
  _PowerupScreenState createState() => _PowerupScreenState();
}

class _PowerupScreenState extends State<PowerupScreen> {
  int countdown = 7; // Countdown time before navigating to chat screen
  late Timer _timer; // Timer for countdown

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
          playerName: widget.playerName,
          avatarID: widget.avatarID,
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
    return Scaffold(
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
                const SizedBox(height: 100), // Space before RoomCodeWidget
              ],
            ),
          ),
          const Positioned(
            left: 50,
            right: 50,
            bottom: 30, // Position of RoomCodeWidget
            child: RoomCodeWidget(
              roomCode: 'YourRoomCode', // Actual room code to be used
            ),
          ),
        ],
      ),
    );
  }
}
