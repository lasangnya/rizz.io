import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/leaderboard/leaderboardScreen.dart';
import 'package:rizz/UI/screens/chatroom/waitingRoomScreen.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/UI/widgets/ActionButton.dart';
import 'package:rizz/UI/widgets/ChatBubble.dart';
import 'package:rizz/UI/widgets/profilePictureNameWidget.dart';

/// ChatScreen is a widget for displaying and managing chat interactions in the game.

class ChatScreen extends StatefulWidget {
  final String playerID;
  final String roomID;

  const ChatScreen({
    Key? key,
    required this.playerID,
    required this.roomID,
  }) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, dynamic>> messages = [];
  final ScrollController _scrollController = ScrollController();

  int playerScore = 0;
  DateTime? lastPressed;

  /// Handles the action when the 'Heart' button is pressed
  void _handleHeart() {
    setState(() {
      messages.add({
        'content': "Hello! How are you?",
        'sentByMe': false,
        'senderName': 'Other Person',
        'time': 'Now',
      });
    });
    _scrollToBottom();
  }

  /// Handles the action when the 'Reject' button is pressed
  void _handleReject() {
    // Navigate to the WaitingRoomScreen or LeaderboardScreen as needed
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WaitingRoomScreen(
          roundNumber: 3,
          playerIDs: [
            {'playerID': widget.playerID},
            {'playerID': widget.playerID},
            {'playerID': widget.playerID},
            // ... other player data
          ],
          roomID: widget.roomID,
        ),
      ),
    );
  }

  /// Handles the action when the 'Send' button is pressed
  void _handleSend() {
    final String messageText = _messageController.text;
    if (messageText.isNotEmpty) {
      setState(() {
        // Add a new message to the chat
        messages.add({
          'content': messageText,
          'sentByMe': true,
          'senderName': 'Sender',
          'time': 'Now',
        });
        _messageController.clear(); // Clear the input field after sending
      });

      _scrollToBottom(); // Automatically scroll to the newest message
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      //WillPopScope monitors the back button.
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
          // navigate back to the start screen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const startScreen(),
            ),
          );
          return false; // Allows the screen to be popped
        }
      },
      // Main UI layout of the ChatScreen
      child: Scaffold(
        body: Container(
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
                  profilePictureName(
                      playerID: widget.playerID), //Left side player
                  //For testing purposes, I passed a test playerID for both left and right players
                  const SizedBox(
                    width: 30,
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
                    width: 30,
                  ),
                  profilePictureName(
                      playerID: widget.playerID), // right side player
                ],
              ),
              // Chat messages displayed in a scrollable list
              Expanded(
                child: ListView.builder(
                  reverse: false,
                  controller: _scrollController,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    return ChatBubble(
                      message: message['content'],
                      isOut: message['sentByMe'],
                      senderName: message['senderName'],
                      time: message['time'],
                    );
                  },
                ),
              ),
              // Heart and Reject action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ActionButton(
                    heart: true,
                    onPressed: _handleHeart,
                  ),
                  const SizedBox(
                    width: 50,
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
        ),
      ),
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
}
