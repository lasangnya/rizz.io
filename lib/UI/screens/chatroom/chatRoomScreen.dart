import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/UI/stateful_widgets/playerGridItem.dart';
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
  Stream<List<String>>? playerIDsStream;
  DateTime? lastPressed;

//adding init funtion to load information at the start,
//we can prevent the whole screen getting refreshed when there is a small change
  @override
  void initState() {
    super.initState();
    _fetchPlayerIDs(); //fetch playerID's when initializing the widget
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
    return WillPopScope(
      onWillPop: () async {
        final now = DateTime.now();
        const maxDuration = Duration(seconds: 2);
        final isWarning =
            lastPressed == null || now.difference(lastPressed!) > maxDuration;

        if (isWarning) {
          lastPressed = DateTime.now();

          const snackBar = SnackBar(
            content: Text('Press back again to exit the game'),
            duration: maxDuration,
          );

          ScaffoldMessenger.of(context)
            ..removeCurrentSnackBar()
            ..showSnackBar(snackBar);

          return false; // Prevents the screen from being popped
        } else {
          // Navigate back to the start screen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const startScreen()),
          );
          return false; // Allows the screen to be popped
        }
      },
      child: Scaffold(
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
                  profilePictureName(playerID: widget.playerID),
                  const SizedBox(height: 20),
                  const Text(
                    "ROUND",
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
                        color: Color(0xFF445069)),
                  ),
                  const SizedBox(height: 30),
                  Expanded(
                    child: StreamBuilder<List<String>>(
                      stream: playerIDsStream, // Your stream of player IDs
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const CircularProgressIndicator();
                        }
                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Text('No players found');
                        }
                        List<String> playerIDs = snapshot.data!;
                        return GridView.builder(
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
                            final isSelected =
                                selectedPlayers.contains(playerID);
                            return PlayerGridItem(
                              playerID: playerID,
                              isSelected: isSelected,
                              onTap: () => _togglePlayerSelection(playerID),
                            );
                          },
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
                            builder: (context) => ChatScreen(
                                  roomId: widget.roomID,
                                  senderId: widget.playerID,
                                  receiverId: widget.playerID,
                                )),
                      );
                    },
                  ),
                  const SizedBox(height: 120),
                ],
              ),
            ),
            Positioned(
              left: 30,
              right: 30,
              bottom: 20,
              child: RoomCodeWidget(roomID: widget.roomID),
            ),
          ],
        ),
      ),
    );
  }

  //method to fetch players currently in the room
  //used stream to update realtime
  void _fetchPlayerIDs() {
    playerIDsStream = FirebaseFirestore.instance
        .collection('rooms')
        .where('id', isEqualTo: widget.roomID)
        .limit(1)
        .snapshots()
        .asyncMap((snapshot) async {
      if (snapshot.docs.isEmpty) return <String>[];
      var roomDoc = snapshot.docs.first;
      var playersSnapshot = await roomDoc.reference.collection('players').get();
      return playersSnapshot.docs
          .map((doc) => doc.id)
          .where((id) =>
              id != widget.playerID) //exclude the current player from the list
          .toList();
    });
  }
}
