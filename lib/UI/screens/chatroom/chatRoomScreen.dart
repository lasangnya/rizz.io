// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/chat/chatScreen.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/UI/widgets/profilePictureNameWidget.dart';

/// ChatRoomScreen allows players to select other players before starting a chat session.
class ChatRoomScreen extends StatefulWidget {
  final String playerName; // Name of the current player
  final String avatarID; // Avatar ID of the current player

  const ChatRoomScreen({
    Key? key,
    required this.playerName,
    required this.avatarID,
  }) : super(key: key);

  @override
  _ChatRoomScreenState createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  List<String> selectedPlayers = []; // List to keep track of selected players

  /// Toggle the selection of a player.
  void _togglePlayerSelection(String playerName) {
    setState(() {
      if (selectedPlayers.contains(playerName)) {
        selectedPlayers.remove(playerName); // Remove player from the list
      } else {
        selectedPlayers.add(playerName); // Add player to the list
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Player data (ideally from game state or backend)
    List<Map<String, String>> players = [
      {'name': 'Candy', 'avatarID': '1'},
      {'name': 'Carl', 'avatarID': '5'},
      {'name': 'Simon', 'avatarID': '7'},
      // ... more player data
    ];

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFE5E5), Color(0xFFFFFFFF)],
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 20),
                profilePictureName(
                  name: widget.playerName,
                  avatarID: widget.avatarID,
                ), // Display current player's profile at the top
                const SizedBox(height: 20),
                // Round information and instructions
                const Text(
                  "ROUND 1",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF445069),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Please select a player to start the game",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.normal,
                    color: Color(0xFF445069),
                  ),
                ),
                const SizedBox(height: 30),
                // Grid of players to select from
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(6.0),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 3 / 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: players.length,
                    itemBuilder: (context, index) {
                      final player = players[index];
                      final isSelected =
                          selectedPlayers.contains(player['name']);
                      return GestureDetector(
                        onTap: () => _togglePlayerSelection(player['name']!),
                        child: Opacity(
                          opacity: isSelected ? 0.3 : 1,
                          child: profilePictureName(
                            name: player['name']!,
                            avatarID: player['avatarID']!,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                buttonTemplate(
                  text: 'Next',
                  color: const Color(0xFF756AB6),
                  textColor: Colors.white,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const ChatScreen()),
                    );
                  },
                ),
                const SizedBox(height: 60),
                const Positioned(
                  left: 50,
                  right: 50,
                  bottom: 30,
                  child: RoomCodeWidget(
                    roomCode: 'YourRoomCode', // Actual room code
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
