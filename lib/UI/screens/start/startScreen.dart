// ignore_for_file: camel_case_types
import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/start/nameConfirmScreen.dart';
import 'package:rizz/UI/screens/start/roomCodeScreen.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';

/// The Start Screen of the application.
/// It provides options to either join an existing room or create a new room.
class startScreen extends StatelessWidget {
  const startScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Background decoration with a linear gradient
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFE5E5), // Light pink color for the top of the gradient
              Color(0xFFFFFFFF), // White color for the bottom of the gradient
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Logo or image placeholder at the top of the screen
            Center(
              child: SizedBox(
                width: 200, // Width of the logo/image
                height: 100, // Height of the logo/image
                child: Image.asset('lib/assets/images/logogray.png',
                    fit: BoxFit.contain), // Logo or image asset
              ),
            ),
            const SizedBox(height: 100.0), // Spacer for padding below the image

            // Buttons for joining or creating a room
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                verticalDirection: VerticalDirection.down,
                children: <Widget>[
                  // Button to join an existing room
                  buttonTemplate(
                    text: 'Join',
                    color: const Color(0xFFFFFFFF), // Button color
                    textColor: const Color(0xFF445069), // Text color
                    onPressed: () {
                      // Navigate to the Room Code Screen when pressed
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const RoomCodeScreen()),
                      );
                    },
                  ),
                  const SizedBox(width: 20), // Spacer between buttons

                  // Button to create a new room
                  buttonTemplate(
                    text: 'Create Room',
                    color: const Color(0xFFFFFFFF), // Button color
                    textColor: const Color(0xFF445069), // Text color
                    onPressed: () {
                      // Navigate to the Name Confirm Screen when pressed
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const NameConfirmScreen(
                                  hasRoomCode: false,
                                  roomCode: "",
                                )),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
