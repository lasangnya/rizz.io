import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/UI/widgets/profilePictureNameWidget.dart';

class LobbyScreen extends StatelessWidget {
  final String roomID;

  const LobbyScreen({
    Key? key,
    required this.roomID,
  }) : super(key: key);

  Stream<List<String>> getPlayersStream(String roomID) {
    // Stream that listens for updates in the players subcollection of the given room
    return FirebaseFirestore.instance
        .collection('rooms')
        .where('id', isEqualTo: roomID)
        .limit(1)
        .snapshots()
        .asyncMap((snapshot) async {
      if (snapshot.docs.isEmpty) return <String>[];
      var roomDoc = snapshot.docs.first;
      var playersSnapshot = await roomDoc.reference.collection('players').get();
      return playersSnapshot.docs.map((doc) => doc.id).toList();
    });
  }

  Stream<int> getPlayerCount(String roomID) {
    // Stream that listens for updates in the players subcollection of the given room for the number of players
    return FirebaseFirestore.instance
        .collection('rooms')
        .where('id', isEqualTo: roomID)
        .limit(1)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Future<int> getMaxPlayerCount(String roomID) async {
    // Stream that checks the max number of players allowed in a room
    final QuerySnapshot = await FirebaseFirestore.instance
        .collection('rooms')
        .where('id', isEqualTo: roomID)
        .limit(1)
        .get();

    if (QuerySnapshot.docs.isNotEmpty) {
      final roomData = QuerySnapshot.docs.first.data();
      final maxPlayerCount = roomData['players'] as int;

      return maxPlayerCount;
    } else {
      throw Exception('Room not found');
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
          children: <Widget>[
            const SizedBox(height: 20),
            const Text(
              "Waiting for players...",
              style: TextStyle(
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
                color: Color(0xFF445069),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<List<String>>(
                stream: getPlayersStream(roomID), // Your stream of player IDs
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Text('Waiting for players to join...');
                  }
                  List<String> playerIDs = snapshot.data!;
                  return FutureBuilder<int>(
                      future: getMaxPlayerCount(
                          roomID), //retrieve max number of players allowed
                      builder: (context, maxPlayersSnapshot) {
                        if (maxPlayersSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const CircularProgressIndicator();
                        }
                        if (!maxPlayersSnapshot.hasData) {
                          return const Text('Error fetching max players...');
                        }

                        // compare max number of players allowed and players joined atm
                        int currentPlayersCount = snapshot.data!.length;
                        int maxPlayersCount = maxPlayersSnapshot.data!;

                        int remainingPlayersCount =
                            maxPlayersCount - currentPlayersCount;

                        return Column(
                          children: [
                            GridView.builder(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3, // Number of items per row
                                crossAxisSpacing:
                                    10, // Spacing between items horizontally
                                mainAxisSpacing:
                                    10, // Spacing between items vertically
                                childAspectRatio: 1, // Aspect ratio of items
                              ),
                              itemCount: playerIDs.length,
                              itemBuilder: (context, index) {
                                final playerID = playerIDs[index];
                                return profilePictureName(
                                    playerID:
                                        playerID); // Your custom widget to display player avatars
                              },
                            ),
                            Text(
                                'Waiting for $remainingPlayersCount more player(s)')
                          ],
                        );
                      });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
