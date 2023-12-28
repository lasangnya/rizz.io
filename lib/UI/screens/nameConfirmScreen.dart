import 'package:flutter/material.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/UI/widgets/profilePictureWidget.dart';
import 'package:rizz/UI/screens/roomConfigurationScreen.dart';
import 'package:rizz/UI/screens/chatRoomScreen.dart'; // Import the chatRoomScreen

class NameConfirmScreen extends StatefulWidget {
  final bool hasRoomCode;

  const NameConfirmScreen({Key? key, required this.hasRoomCode})
      : super(key: key);

  @override
  _NameConfirmScreenState createState() => _NameConfirmScreenState();
}

class _NameConfirmScreenState extends State<NameConfirmScreen> {
  final TextEditingController _nameController = TextEditingController();

  void _confirmAndNavigate() {
    final String enteredName = _nameController.text.trim();
    if (enteredName.isNotEmpty) {
      if (widget.hasRoomCode) {
        // If hasRoomCode is true, go to ChatRoomScreen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatRoomScreen(playerName: enteredName),
          ),
        );
      } else {
        // If hasRoomCode is false, go to RoomConfigurationScreen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                RoomConfigurationScreen(playerName: enteredName),
          ),
        );
      }
    } else {
      // Prompt the user to enter a name if the field is empty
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
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFE5E5),
              Color(0xFFFFFFFF),
            ],
          ),
        ),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            const profilePicture(),
            const SizedBox(height: 20),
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
            buttonTemplate(
              text: 'Confirm',
              color: const Color(0xFFFFFFFF),
              textColor: const Color(0xFF445069),
              onPressed: _confirmAndNavigate, // Call the navigation function
            ),
          ],
        ),
      ),
    );
  }
}
