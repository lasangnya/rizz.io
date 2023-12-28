import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/chatroom/powerupScreen.dart';
import 'package:rizz/UI/screens/start/roomConfigurationScreen.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/UI/widgets/profilePictureWidget.dart';

/// NameConfirmScreen allows the user to confirm their name before joining or creating a room.
class NameConfirmScreen extends StatefulWidget {
  // Indicates whether the user has a room code (joining an existing room)
  final bool hasRoomCode;

  const NameConfirmScreen({Key? key, required this.hasRoomCode})
      : super(key: key);

  @override
  _NameConfirmScreenState createState() => _NameConfirmScreenState();
}

class _NameConfirmScreenState extends State<NameConfirmScreen> {
  // Controller for the text field where the user enters their name
  final TextEditingController _nameController = TextEditingController();

  /// Confirms the entered name and navigates to the appropriate screen based on hasRoomCode.
  void _confirmAndNavigate() {
    final String enteredName = _nameController.text.trim();
    if (enteredName.isNotEmpty) {
      // Navigate to PowerupScreen or RoomConfigurationScreen based on the value of hasRoomCode
      if (widget.hasRoomCode) {
        // Navigate to PowerupScreen if joining an existing room
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PowerupScreen(
              playerName: enteredName,
              avatarID: '1', // Default avatar ID, can be updated as needed
            ),
          ),
        );
      } else {
        // Navigate to RoomConfigurationScreen if creating a new room
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RoomConfigurationScreen(
              playerName: enteredName,
              avatarID: '1', // Default avatar ID, can be updated as needed
            ),
          ),
        );
      }
    } else {
      // Show a snackbar message if the name field is empty
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your name.'),
          duration: Duration(seconds: 2),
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
            colors: [Color(0xFFFFE5E5), Color(0xFFFFFFFF)],
          ),
        ),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            // Profile picture widget (can pass different avatar IDs based on user's choice)
            const profilePicture(
              AvatarID: '1',
            ),
            const SizedBox(height: 20),
            // TextField for entering the player's name
            TextField(
              controller: _nameController,
              maxLength: 10,
              decoration: const InputDecoration(
                labelText: 'Enter your name',
                filled: true,
                fillColor: Color(0xFFFFFFFF),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(15)),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Button to confirm the name and navigate to the next screen
            buttonTemplate(
              text: 'Confirm',
              color: const Color(0xFFFFFFFF),
              textColor: const Color(0xFF445069),
              onPressed: _confirmAndNavigate,
            ),
          ],
        ),
      ),
    );
  }
}
