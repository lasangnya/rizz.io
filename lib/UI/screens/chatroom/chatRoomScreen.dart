// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/UI/screens/chat/chatScreen.dart';
import 'package:rizz/UI/widgets/RoomCodeWidget.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/UI/widgets/profilePictureNameWidget.dart';

class ChatRoomScreen extends StatefulWidget {
  final String roomID;
  final String playerID;
  final int roundNumber;

  const ChatRoomScreen({
    Key? key,
    required this.roomID,
    required this.playerID,
    required this.roundNumber,
  }) : super(key: key);

  @override
  _ChatRoomScreenState createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  List<String> selectedPlayers = [];

  late String _documentID;
  late List<String> _playerIDs;
  late List<String> _playerNames;

  DateTime? lastPressed;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    // Initialize your future variables in initState

    // Get information about the chat room
    getFutureDocumentSnapshotFromRef('rooms', 'id', widget.roomID).then((value) {
      setState(() {
        DocumentSnapshot<Map<String, dynamic>> documentSnapshot = value;
        _documentID = documentSnapshot.id;

        // Get information about the players IDs
        getPlayerIDsFromRef('rooms', _documentID, 'players', 'playerID').then((playerIDs) {
          _playerIDs = playerIDs;
          _playerIDs.remove(widget.playerID);
          if (kDebugMode) {
            print(_playerIDs);
          }

          // Fetch player names for each player ID
          _playerNames = [];
          Future.wait(
            _playerIDs.map((playerID) => getPlayerNameFromRef("players", "id", playerID)),
          ).then((playerNames) {
            setState(() {
              _playerNames = playerNames;
              _isLoading = false;
            });
          });
        });
      });
    });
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
    if (_isLoading) {
      return const CircularProgressIndicator();
    }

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
            playerID: widget.playerID,
          ),
          const SizedBox(height: 20),
          Text(
            "Round ${widget.roundNumber.toString()}" ,
            textAlign: TextAlign.center,
            style: const TextStyle(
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
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 3 / 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: _playerIDs.length,
              itemBuilder: (context, index) {
                final playerID = _playerIDs[index];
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
          ),
          buttonTemplate(
            text: 'Next',
            color: const Color(0xFF756AB6),
            textColor: Colors.white,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatScreen(roomID: widget.roomID, senderID: widget.playerID, receiverID: selectedPlayers.first),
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
              roomID: widget.roomID,
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Stream<QuerySnapshot> getPlayers(String documentID) {
    return FirebaseFirestore.instance
        .collection('rooms')
        .doc(documentID)
        .collection('players')
        .snapshots();
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> getFutureDocumentSnapshotFromRef(
      String ref, String field, String value) async {
    CollectionReference<Map<String, dynamic>> collectionRef =
    FirebaseFirestore.instance.collection(ref);

    QuerySnapshot<Map<String, dynamic>> querySnapshot =
    await collectionRef.where(field, isEqualTo: value).get();

    return querySnapshot.docs.first;
  }

  Future<List<String>> getPlayerIDsFromRef(
      String ref, String documentID, String subRef, String field) async {
    CollectionReference<Map<String, dynamic>> collectionRef =
    FirebaseFirestore.instance.collection(ref).doc(documentID).collection(subRef);

    QuerySnapshot<Map<String, dynamic>> querySnapshot =
    await collectionRef.get();

    List<String> playerIDs = [];

    for (DocumentSnapshot<Map<String, dynamic>> documentSnapshot
    in querySnapshot.docs) {
      String playerID = documentSnapshot.data()?[field] ?? '';
      playerIDs.add(playerID);
    }

    return playerIDs;
  }

  Future<String> getPlayerNameFromRef(
      String ref, String field, String value) async {
    CollectionReference<Map<String, dynamic>> collectionRef =
    FirebaseFirestore.instance.collection(ref);

    QuerySnapshot<Map<String, dynamic>> querySnapshot =
    await collectionRef.where(field, isEqualTo: value).get();

    DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
        querySnapshot.docs.first;

    String playerName = documentSnapshot.data()?['name'] ?? '';

    return playerName;
  }
}
