import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/chatRoomScreen.dart';
import 'package:rizz/UI/screens/leaderboardScreen.dart';
import 'package:rizz/UI/widgets/ActionButton.dart';
import 'package:rizz/UI/widgets/ChatBubble.dart';
import 'package:rizz/UI/widgets/profilePictureNameWidget.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, dynamic>> messages = [];
  final ScrollController _scrollController = ScrollController();

  int playerScore = 0;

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

  void _handleReject() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LeaderboardScreen(),
      ),
    );
  }

  void _handleSend() {
    final String messageText = _messageController.text;
    if (messageText.isNotEmpty) {
      setState(() {
        messages.add({
          'content': messageText,
          'sentByMe': true,
          'senderName': 'Sender',
          'time': 'Now',
        });
        _messageController.clear();
      });

      _scrollToBottom();

      // Scroll to the bottom of the list to show the new message
      /*if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0, // Since the list is reversed, 0 is the bottom of the list
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }*/
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                profilePictureName(name: "Receiver"),
                SizedBox(
                  width: 100,
                ),
                Column(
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
                SizedBox(
                  width: 100,
                ),
                profilePictureName(name: "Sender"),
              ],
            ),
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
    );
  }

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
