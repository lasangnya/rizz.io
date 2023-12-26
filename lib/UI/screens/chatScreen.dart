import 'package:flutter/material.dart';
import 'package:rizz/UI/widgets/ActionButton.dart';
import 'package:rizz/UI/widgets/ChatBubble.dart';
import 'package:rizz/UI/widgets/profilePictureName.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Map<String, dynamic>> messages =
      []; // This would be your chat messages
  int playerScore = 0; // Player's score

  void _handleHeart() {
    setState(() {
      playerScore += 1;
    });
  }

  void _handleReject() {
    // Implement logic to move to chat with the next person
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
                // Receiver profile
                profilePictureName(name: "Receiver"),
                SizedBox(
                  width: 50,
                ),
                // Countdown timer
                Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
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
                    ]),
                SizedBox(
                  width: 50,
                ),
                // Sender profile
                profilePictureName(name: "Sender"),
              ],
            ),
            Expanded(
              child: ListView.builder(
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final message = messages[index];
                  return ChatBubble(
                    message: message['content'],
                    isOut: true,
                  );
                },
              ),
            ),

            // Action buttons for heart and reject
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
            const SizedBox(
              height: 20,
            ),
            // Bottom text field
            TextField(
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFFFFFFF),
                hintText: "Start typing",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
