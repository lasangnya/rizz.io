// I created a seperate class named chatbox in the folder db. Add this to where you see fit.
//Also I was planning to save messages related to each room to as a seperate collection.
//so messages can be retrieved faster
//or may be we can save it in rounds. I was thinking like this.
//But it can be different. Anyways we have to find a way to retieve messages faster.

//every message should contain
//room ID
//sender
//receiver
//message
//time
//round number

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ChatBox widget: Manages the chat interface for a specific room.
class ChatBox extends StatefulWidget {
  final String roomId; // Identifier for the chat room
  final String senderId; // Identifier for the chat room
  final String receiverId; // Identifier for the chat room


  const ChatBox({
    Key? key,
    required this.roomId,
    required this.senderId,
    required this.receiverId
  }) : super(key: key);

  @override
  _ChatBoxState createState() => _ChatBoxState();
}

class _ChatBoxState extends State<ChatBox> {
  final TextEditingController _messageController = TextEditingController(); // Controller for the message input field.

  @override
  Widget build(BuildContext context) {
    // The main build method for the widget. It lays out the message list and the message input field.
    return Column(
      children: [
        _buildMessageList(), // Displays the list of messages.
        _buildMessageInput(), // Displays the input field for typing new messages.
      ],
    );
  }

  Widget _buildMessageList() {
    return Expanded(
      child: FutureBuilder<Widget>(
        future: _buildMessageListContent(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          } else {
            return snapshot.data ?? Container(); // Return the content or an empty container in case of null.
          }
        },
      ),
    );
  }

  // Asynchronous method to build the content of the message list.
  Future<Widget> _buildMessageListContent() async {
    Future<String> futureSender =
    getPlayerNameFromRef('players', 'id', widget.senderId);
    String sender = await futureSender;

    Future<String> futureReceiver =
    getPlayerNameFromRef('players', 'id', widget.receiverId);
    String receiver = await futureReceiver;

    Future<DocumentSnapshot<Map<String, dynamic>>> FutureDocumentSnapshot =
    getFutureDocumentSnapshotFromRef('rooms', 'id', widget.roomId);

    DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
    await FutureDocumentSnapshot;

    String documentID = documentSnapshot.id;

    return StreamBuilder<QuerySnapshot>(
      stream: getMessages(documentID),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text('Error: ${snapshot.error}');
        switch (snapshot.connectionState) {
          case ConnectionState.waiting:
            return Center(child: CircularProgressIndicator());
          default:
            return ListView(
              children: snapshot.data!.docs.map((DocumentSnapshot document) {
                Map<String, dynamic> data = document.data() as Map<String, dynamic>;
                return ListTile(
                  title: Text(data['message']),
                  subtitle: Text('From: $sender - To: $receiver'),
                );
              }).toList(),
            );
        }
      },
    );
  }


  // Widget to build the message input area.
  Widget _buildMessageInput() {
    return Padding(
      padding: EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController, // Text input controller.
              decoration: InputDecoration(labelText: 'Type a message'),
            ),
          ),
          IconButton(
            icon: Icon(Icons.send),
            onPressed: () {
              _sendMessage(); // Send message when the send button is pressed.
            },
          ),
        ],
      ),
    );
  }

  // Function to handle sending a message.
  void _sendMessage() {
    final messageText = _messageController.text; // Getting text from the input field.
    if (messageText.isNotEmpty) {
      // Replace 'sender' and 'receiver' with actual user data.
      sendMessage(widget.roomId, widget.senderId, widget.receiverId, messageText, 1); // Sending the message to Firestore.
      _messageController.clear(); // Clearing the input field after sending.
    }
  }
}

// Function to send a message to Firestore.
Future<void> sendMessage(String roomId, String senderId, String receiverId, String message, int roundNumber) async {

  Future<DocumentSnapshot<Map<String, dynamic>>> FutureDocumentSnapshot =
  getFutureDocumentSnapshotFromRef('rooms', 'id', roomId);

  DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
  await FutureDocumentSnapshot;

  String documentID = documentSnapshot.id;

  await FirebaseFirestore.instance.collection('rooms').doc(documentID).collection('messages').add({
    'roomId': roomId,       // Room ID.
    'sender': senderId,       // Sender ID or name.
    'receiver': receiverId,   // Receiver ID or name.
    'message': message,     // Message text.
    'time': FieldValue.serverTimestamp(), // Timestamp of the message.
    'roundNumber': roundNumber, // Round number for the message.
  });
}



// Stream function to get messages from Firestore in real-time.
Stream<QuerySnapshot> getMessages(String documentID) {
  return FirebaseFirestore.instance
      .collection('rooms')
      .doc(documentID)
      .collection('messages')
      .orderBy('time') // Ordering messages by timestamp.
      .snapshots(); // Real-time updates.
}

Future<DocumentSnapshot<Map<String, dynamic>>> getFutureDocumentSnapshotFromRef(String Ref, String field, String value) async {
  CollectionReference<Map<String, dynamic>> collectionRef =
  FirebaseFirestore.instance.collection(Ref);

  // Create a query to retrieve documents where the specified field matches the value
  QuerySnapshot<Map<String, dynamic>> querySnapshot =
      await collectionRef.where(field, isEqualTo: value).get();

  return querySnapshot.docs.first;
}


Future<String> getPlayerNameFromRef(String Ref, String field, String value) async {
  CollectionReference<Map<String, dynamic>> collectionRef =
  FirebaseFirestore.instance.collection(Ref);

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
