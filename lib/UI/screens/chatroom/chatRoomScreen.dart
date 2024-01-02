import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/UI/widgets/profilePictureNameWidget.dart';
import 'package:rizz/UI/screens/chat/chatScreen.dart';

/// ChatRoomScreen allows players to select other players before starting a chat session.
class ChatRoomScreen extends StatefulWidget {
  final String playerID;
  final String roomID;

  const ChatRoomScreen({
    Key? key,
    required this.playerID,
    required this.roomID,
  }) : super(key: key);

  @override
  _ChatRoomScreenState createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  List<String> selectedPlayers = [];

  Future<List<String>> _fetchPlayerIDs() async {
    List<String> playerIDs = [];
    try {
      // Access the specific room document using the roomID
      var roomSnapshot = await FirebaseFirestore.instance
          .collection('rooms')
          .where('id', isEqualTo: widget.roomID)
          .limit(1)
          .get();

      // Check if the room exists
      if (roomSnapshot.docs.isNotEmpty) {
        // Access the players subcollection of this room
        var playersSnapshot =
            await roomSnapshot.docs.first.reference.collection('players').get();

        // Add each playerID to the list
        for (var player in playersSnapshot.docs) {
          String checkingPlayerID;
          playerIDs.add(player.id);
        }
      }
    } catch (e) {
      print('Error fetching player IDs: $e');
    }
    return playerIDs;
  }

  void _togglePlayerSelection(String playerID) {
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
                  playerID: widget.playerID,
                ),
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
                FutureBuilder<List<String>>(
                  future: _fetchPlayerIDs(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const CircularProgressIndicator();
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Text('No players found');
                    }
                    List<String> playerIDs = snapshot.data!;
                    return Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(6.0),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 3 / 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: playerIDs.length,
                        itemBuilder: (context, index) {
                          final playerID = playerIDs[index];
                          final isSelected = selectedPlayers.contains(playerID);
                          return GestureDetector(
                            onTap: () => _togglePlayerSelection(playerID),
                            child: Opacity(
                              opacity: isSelected ? 0.3 : 1,
                              child: profilePictureName(
                                playerID: playerID,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
                buttonTemplate(
                  text: 'Next',
                  color: const Color(0xFF756AB6),
                  textColor: Colors.white,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ChatScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 60),
                Positioned(
                  left: 50,
                  right: 50,
                  bottom: 30,
                  child: RoomCodeWidget(
                    roomCode: widget.roomID,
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
