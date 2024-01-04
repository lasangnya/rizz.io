// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/UI/stateful_widgets/playerGridItem.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/UI/widgets/profilePictureNameWidget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


/// ChatRoomScreen allows players to select other players before starting a chat session.
class ChatRoomScreen extends StatefulWidget {
  final String roomID; // Identifier for the chat room
  final String avatarID; // Avatar ID of the current player

  const ChatRoomScreen({
    Key? key,
    required this.roomID,
    required this.avatarID,
  }) : super(key: key);

  @override
  _ChatRoomScreenState createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  List<String> selectedPlayers = [];
  List<String> playerIDs = [];
  DateTime? lastPressed;



  /// Toggle the selection of a player.
  void _togglePlayerSelection(String playerName) {
    setState(() {
      if (selectedPlayers.contains(playerID)) {
        selectedPlayers.remove(playerID);
      } else {
        selectedPlayers.add(playerID);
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
      body: StreamBuilder<QuerySnapshot>(
        stream: getPlayers(widget.roomID),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const CircularProgressIndicator(); // or another loading indicator
          } else if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          } else {
            // Iterate through the documents in the snapshot
            snapshot.data!.docs.cast<QueryDocumentSnapshot<Map<String, dynamic>>>().forEach((document) {
              // Access the data from each document
              Map<String, dynamic> data = document.data();
              if (kDebugMode) {
                print('Player ID: ${document.id} which should be also ${data['playerID']}');
              }
              // Add any other fields you want to print
            });

            // Your UI code can go here
            return Container(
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
                    name: "widget.playerName",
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
                            builder: (context) => ChatScreen(roomId: 'VT29',senderId: '1064',receiverId: '7234')),
                      );
                    },
                  ),
                  SizedBox(height: 60),
                  Positioned(
                    left: 50,
                    right: 50,
                    bottom: 30,
                    child: RoomCodeWidget(
                      roomCode: widget.roomID, // Actual room code
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Stream<QuerySnapshot> getPlayers(
      String documentID) {
    return FirebaseFirestore.instance
        .collection('rooms')
        .doc(documentID)
        .collection('players')
        .snapshots(); // Real-time updates.
  }
}
