import 'package:flutter/material.dart';

class ChatBubble extends StatelessWidget {
  final String message;
  final bool isOut; // Determines the side and color of the chat bubble

  const ChatBubble({
    Key? key,
    required this.message,
    required this.isOut,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isOut ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isOut ? const Color(0xFF756AB6) : const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          message,
          style: TextStyle(
            color: isOut ? const Color(0xFFFFFFFF) : const Color(0xFF756AB6),
          ),
        ),
      ),
    );
  }
}
