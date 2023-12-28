import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/start/nameConfirmScreen.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';

/// RoomCodeScreen allows a user to join a game room by entering a room code.
class RoomCodeScreen extends StatefulWidget {
  const RoomCodeScreen({Key? key}) : super(key: key);

  @override
  _RoomCodeScreenState createState() => _RoomCodeScreenState();
}

class _RoomCodeScreenState extends State<RoomCodeScreen> {
  // Text editing controller for the room code input field
  final TextEditingController _roomCodeController = TextEditingController();

  /// Function to handle the 'Join' button press.
  /// It navigates to the NameConfirmScreen if a room code is entered.
  void _onJoinPressed() {
    String roomCode = _roomCodeController.text.trim();
    if (roomCode.isNotEmpty) {
      // If room code is not empty, navigate to NameConfirmScreen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const NameConfirmScreen(hasRoomCode: true),
        ),
      );
    } else {
      // If room code is empty, show a snackbar prompting the user to enter a code
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the room code'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Background gradient decoration
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFE5E5), // Start color of the gradient
              Color(0xFFFFFFFF), // End color of the gradient
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Center(
              child: SizedBox(
                width: 200, // Width for the logo image
                height: 100, // Height for the logo image
                child: Image.asset(
                  'lib/assets/images/logogray.png', // Path to the logo image
                  fit: BoxFit.contain, // Fit the image within the SizedBox
                ),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              // TextField for entering the room code
              child: TextField(
                controller: _roomCodeController,
                decoration: InputDecoration(
                  hintText: "Enter Room Code",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              // Button to join the chat room
              child: buttonTemplate(
                text: 'Join',
                color: const Color(0xFFFFFFFF),
                textColor: const Color(0xFF445069),
                onPressed: _onJoinPressed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
