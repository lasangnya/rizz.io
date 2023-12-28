// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/chatScreen.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/UI/widgets/profilePictureNameWidget.dart';

class ChatRoomScreen extends StatefulWidget {
  final String playerName;

  const ChatRoomScreen({Key? key, required this.playerName}) : super(key: key);

  @override
  _ChatRoomScreenState createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  List<String> selectedPlayers = [];

  void _togglePlayerSelection(String playerName) {
    setState(() {
      if (selectedPlayers.contains(playerName)) {
        selectedPlayers.remove(playerName);
      } else {
        selectedPlayers.add(playerName);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // This would ideally come from your game state or backend
    List<Map<String, String>> players = [
      {'name': 'Candy', 'avatar': 'assets/candy.png'},
      {'name': 'Carl', 'avatar': 'assets/candy.png'},
      {'name': 'Simon', 'avatar': 'assets/candy.png'},
      {'name': 'Amaya', 'avatar': 'assets/candy.png'},
      {'name': 'Rashmi', 'avatar': 'assets/candy.png'},
      {'name': 'Robert', 'avatar': 'assets/candy.png'},
      // Add more player data here
    ];

    return Scaffold(
      body: Stack(
        children: [
          Container(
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
            child: Column(
              children: [
                const SizedBox(height: 20),
                profilePictureName(
                  name: widget.playerName,
                  initials: "",
                ), // Top player profile
                const SizedBox(height: 20),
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
                          opacity: isSelected ? 0.5 : 1,
                          child: profilePictureName(name: player['name']!),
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
                    roomCode:
                        'YourRoomCode', // Replace with your actual room code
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
