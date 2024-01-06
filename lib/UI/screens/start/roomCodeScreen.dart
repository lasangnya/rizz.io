// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/start/nameConfirmScreen.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/db/roomCheck.dart';

class RoomCodeScreen extends StatefulWidget {
  const RoomCodeScreen({Key? key}) : super(key: key);

  @override
  _RoomCodeScreenState createState() => _RoomCodeScreenState();
}

class _RoomCodeScreenState extends State<RoomCodeScreen> {
  // Controller for the room code input field
  final TextEditingController _roomCodeController = TextEditingController();

  // Function to be called when 'Join' button is pressed
  void _onJoinPressed() async {
    // Trim the entered room code to remove any leading/trailing whitespace
    String roomCode = _roomCodeController.text.trim();

    final RoomChecker _roomChecker = RoomChecker();

    // Check if the room code is not empty
    if (roomCode.isNotEmpty) {
      // Asynchronously check if the room exists using the RoomChecker class
      bool isRoomExisting = await _roomChecker.isRoomExisting(roomCode);
      bool canJoin = await _roomChecker.canJoinRoom(roomCode);

      // If the room exists, navigate to NameConfirmScreen with room details
      if (isRoomExisting && canJoin) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => NameConfirmScreen(
              hasRoomCode: true,
              roomCode: roomCode, // Pass the entered room code
            ),
          ),
        );
      } else if (isRoomExisting && !canJoin) {
        // Show a snackbar if no such room exists
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Room is full'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else if (!isRoomExisting) {
        // Show a snackbar if no such room exists
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Room does not exist'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      // Show a snackbar if the room code field is empty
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
    // Building the UI for RoomCodeScreen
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
            // Logo Image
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
            // TextField for entering room code
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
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
            // Join button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: buttonTemplate(
                text: 'Join',
                color: const Color(0xFFFFFFFF),
                textColor: const Color(0xFF445069),
                onPressed: _onJoinPressed, // Call the join room function
              ),
            ),
          ],
        ),
      ),
    );
  }
}
