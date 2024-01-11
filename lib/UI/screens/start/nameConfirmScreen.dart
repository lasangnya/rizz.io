// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/chatroom/powerupScreen.dart';
import 'package:rizz/UI/screens/start/avatarSelectionScreen.dart';
import 'package:rizz/UI/screens/start/lobbyScreen.dart';
import 'package:rizz/UI/screens/start/roomConfigurationScreen.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/UI/widgets/profilePictureWidget.dart';
import 'package:rizz/screens/playerCreate.dart';
import 'package:rizz/db/addPlayertoRoom.dart'; // Import your AddPlayertoRoom class

class NameConfirmScreen extends StatefulWidget {
  final bool hasRoomCode;
  final String roomCode;

  const NameConfirmScreen({
    Key? key,
    required this.hasRoomCode,
    required this.roomCode,
  }) : super(key: key);

  @override
  _NameConfirmScreenState createState() => _NameConfirmScreenState();
}

class _NameConfirmScreenState extends State<NameConfirmScreen> {
  final TextEditingController _nameController = TextEditingController();
  final AddPlayertoRoom _addPlayertoRoom =
      AddPlayertoRoom(); // Instantiate AddPlayertoRoom

  String selectedAvatarID = '1'; //default value to hold the avatarID

  void _confirmAndNavigate() async {
    final String enteredName = _nameController.text.trim();

    if (enteredName.isNotEmpty) {
      // Use the PlayerCreateHandler to add the player to Firestore and get an ID
      String playerID = await PlayerCreateHandler.addPlayerToFirestore(
        playerName: enteredName,
        avatarID: selectedAvatarID, // write the selected AvatarID
      );

      if (widget.hasRoomCode) {
        // Use the AddPlayertoRoom class to add the player to the room
        bool playerAdded = await _addPlayertoRoom.addPlayerToRoom(
          roomID: widget.roomCode,
          playerID: playerID,
        );

        if (playerAdded) {
          // If the player was successfully added, navigate to the PowerupScreen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LobbyScreen(
                playerID: playerID,
                roomID: widget.roomCode,
              ),
            ),
          );
        } else {
          // Handle the case where the player couldn't be added to the room
          // Show an error message or take other appropriate actions
        }
      } else {
        // If not joining an existing room, navigate to the RoomConfigurationScreen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RoomConfigurationScreen(
              playerID: playerID,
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

  void _onEditAvatarPressed() async {
    //wait for the selectedAvartID from avatarSelectionScreen
    final selectedAvatar = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AvatarSelectionScreen(),
      ),
    );

    // If an avatar was selected, update the state
    if (selectedAvatar != null) {
      setState(() {
        selectedAvatarID =
            selectedAvatar.toString(); // Update the selected avatar ID
      });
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
            colors: [Color(0xFFFFE5E5), Color(0xFFFFFFFF)],
          ),
        ),
        padding: const EdgeInsets.all(20.0),
        child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Stack(
                alignment: Alignment.centerRight,
                children: [
                  profilePicture(
                    AvatarID: selectedAvatarID,
                  ),
                  //pencil edit button
                  Positioned(
                      right: 0,
                      bottom: 0,
                      child: FloatingActionButton(
                        mini: true,
                        onPressed: _onEditAvatarPressed,
                        backgroundColor: Colors.white,
                        child: const Icon(
                          Icons.edit,
                          color: Color(0xFF445069),
                        ),
                      )),
                ],
              ),
              const SizedBox(height: 30),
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
                onPressed: _confirmAndNavigate,
              ),
            ]),
      ),
    );
  }
}
