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

  const ChatBox({Key? key, required this.roomId}) : super(key: key);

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

  // Widget to build the message list.
  Widget _buildMessageList() {
    return Expanded(
      child: StreamBuilder<QuerySnapshot>(
        stream: getMessages(widget.roomId), // Listening to the stream of messages from Firestore.
        builder: (context, snapshot) {
          if (snapshot.hasError) return Text('Error: ${snapshot.error}');
          switch (snapshot.connectionState) {
            case ConnectionState.waiting:
              return Center(child: CircularProgressIndicator()); // Show loading indicator while waiting for data.
            default:
              return ListView(
                children: snapshot.data!.docs.map((DocumentSnapshot document) {
                  Map<String, dynamic> data = document.data() as Map<String, dynamic>;
                  return ListTile(
                    title: Text(data['message']), // Displaying the message text.
                    subtitle: Text('From: ${data['sender']} - To: ${data['receiver']}'), // Displaying sender and receiver.
                  );
                }).toList(),
              );
          }
        },
      ),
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
      sendMessage(widget.roomId, 'senderId', 'receiverId', messageText, 1); // Sending the message to Firestore.
      _messageController.clear(); // Clearing the input field after sending.
    }
  }
}

// Function to send a message to Firestore.
Future<void> sendMessage(String roomId, String sender, String receiver, String message, int roundNumber) async {
  await FirebaseFirestore.instance.collection('rooms').doc(roomId).collection('messages').add({
    'roomId': roomId,       // Room ID.
    'sender': sender,       // Sender ID or name.
    'receiver': receiver,   // Receiver ID or name.
    'message': message,     // Message text.
    'time': FieldValue.serverTimestamp(), // Timestamp of the message.
    'roundNumber': roundNumber, // Round number for the message.
  });
}

// Stream function to get messages from Firestore in real-time.
Stream<QuerySnapshot> getMessages(String roomId) {
  return FirebaseFirestore.instance
      .collection('rooms')
      .doc(roomId)
      .collection('messages')
      .orderBy('time') // Ordering messages by timestamp.
      .snapshots(); // Real-time updates.
}
