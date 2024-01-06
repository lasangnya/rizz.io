import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/leaderboard/leaderboardScreen.dart';
import 'package:rizz/UI/screens/chatroom/waitingRoomScreen.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/UI/widgets/ActionButton.dart';
import 'package:rizz/UI/widgets/ChatBubble.dart';
import 'package:rizz/UI/widgets/profilePictureNameWidget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// ChatScreen is a widget for displaying and managing chat interactions in the game.

class ChatScreen extends StatefulWidget {
  final String roomID; // Identifier for the chat room
  final String senderID; // Identifier for the sender
  final String receiverID; // Identifier for the receiver

  const ChatScreen({
    Key? key,
    required this.roomID,
    required this.senderID,
    required this.receiverID,
  }) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  int playerScore = 0;
  late Future<DocumentSnapshot<Map<String, dynamic>>> _futureDocumentSnapshot;
  late String _documentID;
  late Future<String> _futureSender;
  late Future<String> _futureReceiver;
  late String _senderName;
  late String _receiverName;

  DateTime? lastPressed;

  void initState() {
    super.initState();

    // Initialize your future variables in initState

    // Get information about the chat room
    _futureDocumentSnapshot =
        getFutureDocumentSnapshotFromRef('rooms', 'id', widget.roomID);
    // Set up listeners to update chat room
    _futureDocumentSnapshot.then((value) {
      setState(() {
        DocumentSnapshot<Map<String, dynamic>> documentSnapshot = value;
        _documentID = documentSnapshot.id;
      });
    });

    // Get information about the Sender and the the Receiver
    _futureSender = getPlayerNameFromRef('players', 'id', widget.senderID);
    _futureReceiver = getPlayerNameFromRef('players', 'id', widget.receiverID);

    // Set up listeners to update sender and receiver names
    _futureSender.then((value) {
      setState(() {
        _senderName = value;
      });
    });

    _futureReceiver.then((value) {
      setState(() {
        _receiverName = value;
      });
    });
  }

  /// Handles the action when the 'Heart' button is pressed
  void _handleHeart() {
    _scrollToBottom();
  }

  /// Handles the action when the 'Reject' button is pressed
  void _handleReject() {
    // // Navigate to the WaitingRoomScreen or LeaderboardScreen as needed
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => WaitingRoomScreen(
    //       roundNumber: 3,
    //       playerIDs: [
    //         {'playerID': widget.playerID},
    //         {'playerID': widget.playerID},
    //         {'playerID': widget.playerID},
    //         // ... other player data
    //       ],
    //       roomID: widget.roomID,
    //     ),
    //   ),
    // );
  }

  /// Handles the action when the 'Send' button is pressed
  void _handleSend() {
    final String messageText = _messageController.text;
    if (messageText.isNotEmpty) {
      setState(() {
        // Add a new message to the chat
        sendMessage(_documentID, _senderName, _receiverName, widget.roomID,
            widget.senderID, widget.receiverID, messageText, 1);
        _messageController.clear(); // Clear the input field after sending
      });

      _scrollToBottom(); // Automatically scroll to the newest message
    }
  }

  @override
  Widget build(BuildContext context) {
    // Main UI layout of the ChatScreen
    return Scaffold(
      body: FutureBuilder(
        // Use FutureBuilder to handle asynchronous data loading
        future: Future.wait([
          _futureDocumentSnapshot,
          _futureSender,
          _futureReceiver,
        ]),
        builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          } else {
            // The rest of your build method using extracted values
            return Container(
              padding: const EdgeInsets.all(16),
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
                  // Profile pictures and round information at the top
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      profilePictureName(playerID: widget.receiverID,),
                      const SizedBox(
                        width: 100,
                      ),
                      const Column(
                        children: [
                          Text(
                            "ROUND 1",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF445069),
                            ),
                          ),
                          Text(
                            "00:28",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                              color: Color(0xFF445069),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        width: 100,
                      ),
                      profilePictureName(playerID: widget.senderID,),
                    ],
                  ),
                  // Chat messages displayed in a scrollable list
                  Expanded(
                      child: _buildChatBubbleContent(_documentID, _senderName)),
                  // Heart and Reject action buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ActionButton(
                        heart: true,
                        onPressed: _handleHeart,
                      ),
                      const SizedBox(
                        width: 100,
                      ),
                      ActionButton(
                        heart: false,
                        onPressed: _handleReject,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Chat input field and send button
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFFFFFFFF),
                            hintText: "Start typing",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send),
                        color: const Color(0xFF756AB6),
                        onPressed: _handleSend,
                      ),
                    ],
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  // Asynchronous method to build the content of the message list.
  Widget _buildChatBubbleContent(String documentID, String sender) {
    // Stream to get real-time messages
    return StreamBuilder<QuerySnapshot>(
      stream: getMessages(documentID, widget.senderID, widget.receiverID, 1),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text('Error: ${snapshot.error}');
        switch (snapshot.connectionState) {
          case ConnectionState.waiting:
            return const Center(child: CircularProgressIndicator());
          default:
            return ListView(
              controller: _scrollController,
              children: snapshot.data!.docs.map((DocumentSnapshot document) {
                Map<String, dynamic> data =
                    document.data() as Map<String, dynamic>;
                // Check if the message is from the sender
                bool isSender = data['sender'] == sender;
                return ChatBubble(
                  message: data['message'],
                  isOut: isSender,
                  senderName: data['sender'],
                  time: data['time'].toString(),
                );
              }).toList(),
            );
        }
      },
    );
  }

  /// Scrolls to the bottom of the chat when a new message is sent or received
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent, // Scroll to the bottom
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  // Stream function to get messages from Firestore in real-time.
  Stream<QuerySnapshot> getMessages(
      String documentID, String senderId, String receiverId, int roundNumber) {
    // Create a common subcollection ID by combining sender and receiver IDs in ascending order
    String subcollectionId = senderId.compareTo(receiverId) < 0
        ? '${senderId}_$receiverId'
        : '${receiverId}_$senderId';

    return FirebaseFirestore.instance
        .collection('rooms')
        .doc(documentID)
        .collection('messages')
        .doc(subcollectionId) // Use the common subcollection ID
        .collection('messages') // Subcollection for messages
        .where('roundNumber', isEqualTo: roundNumber) // Filter by roundNumber
        .orderBy('time') // Ordering messages by timestamp.
        .snapshots(); // Real-time updates.
  }

// Function to send a message to Firestore.
  Future<void> sendMessage(
      String documentID,
      String sender,
      String receiver,
      String roomId,
      String senderId,
      String receiverId,
      String message,
      int roundNumber) async {
    // Create a common subcollection ID by combining sender and receiver IDs in ascending order
    String subcollectionId = senderId.compareTo(receiverId) < 0
        ? '${senderId}_$receiverId'
        : '${receiverId}_$senderId';

    await FirebaseFirestore.instance
        .collection('rooms')
        .doc(documentID)
        .collection('messages')
        .doc(subcollectionId) // Use the subcollection ID
        .collection('messages') // Create a subcollection for messages
        .add({
      'roomId': roomId, // Room ID.
      'sender': sender, // Sender ID or name.
      'receiver': receiver, // Receiver ID or name.
      'message': message, // Message text.
      'time': FieldValue.serverTimestamp(), // Timestamp of the message.
      'roundNumber': roundNumber, // Round number for the message.
    });
  }

  // Function to get a future document snapshot from Firestore.
  Future<DocumentSnapshot<Map<String, dynamic>>>
      getFutureDocumentSnapshotFromRef(
          String ref, String field, String value) async {
    CollectionReference<Map<String, dynamic>> collectionRef =
        FirebaseFirestore.instance.collection(ref);

    // Create a query to retrieve documents where the specified field matches the value
    QuerySnapshot<Map<String, dynamic>> querySnapshot =
        await collectionRef.where(field, isEqualTo: value).get();

    return querySnapshot.docs.first;
  }

// Function to get player name from Firestore.
  Future<String> getPlayerNameFromRef(
      String ref, String field, String value) async {
    CollectionReference<Map<String, dynamic>> collectionRef =
        FirebaseFirestore.instance.collection(ref);

    // Create a query to retrieve documents where the specified field matches the value
    QuerySnapshot<Map<String, dynamic>> querySnapshot =
        await collectionRef.where(field, isEqualTo: value).get();

    // Retrieve the first document from the result
    DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
        querySnapshot.docs.first;

    // Access the "name" field from the document
    String playerName = documentSnapshot.data()?['name'] ?? '';

    return playerName;
  }
}
