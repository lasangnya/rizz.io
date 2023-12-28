import 'package:flutter/material.dart';

/// ChatBubble is a custom widget for displaying chat messages in a chat interface.
/// It creates a bubble-like UI for each message with customizable alignment and style.
class ChatBubble extends StatelessWidget {
  // The actual text message to be displayed in the chat bubble.
  final String message;
  // Flag to determine the message sender: true for outgoing (self), false for incoming (other).
  final bool isOut;
  // Name of the sender. Useful for displaying sender's information.
  final String senderName;
  // Timestamp or time information of the message.
  final String time;

  const ChatBubble({
    Key? key,
    required this.message,
    required this.isOut,
    required this.senderName,
    required this.time,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Aligns the chat bubble to the right if it's an outgoing message, otherwise to the left.
    return Align(
      alignment: isOut ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        // Aligns text to the right for outgoing messages, to the left for incoming messages.
        crossAxisAlignment:
            isOut ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // The container for the chat bubble.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              // Changes the color of the chat bubble based on whether it's outgoing or incoming.
              color: isOut ? const Color(0xFF756AB6) : const Color(0xFFFFFFFF),
              borderRadius: BorderRadius.circular(20),
            ),
            // The actual message text.
            child: Text(
              message,
              style: TextStyle(
                // Changes the text color based on whether it's outgoing or incoming.
                color:
                    isOut ? const Color(0xFFFFFFFF) : const Color(0xFF756AB6),
              ),
            ),
          ),
          // Optional: Uncomment below to display sender's name and time below the message bubble.
          /*Text(
            '$senderName, $time',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),*/
        ],
      ),
    );
  }
}
