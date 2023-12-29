import 'package:flutter/material.dart';
import '../db/chatbox.dart';

class chatSelection extends StatefulWidget {
  final String roomId; // Identifier for the chat room
  final String mainId; // Identifier for the main player
  final List<String> playersIds; // Identifier for the other players

  const chatSelection({
    Key? key,
    required this.roomId,
    required this.mainId,
    required this.playersIds,
  }) : super(key: key);

  @override
  _chatSelectionState createState() => _chatSelectionState();
}

class _chatSelectionState extends State<chatSelection> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat Selection'),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: widget.playersIds.map((playerId) {
              // Check if the playerId is not the same as mainId
              if (playerId != widget.mainId) {
                return buildPlayerCard(playerId);
              } else {
                // If playerId is the same as mainId, return an empty container
                return Container();
              }
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget buildPlayerCard(String playerId) {
    String room = widget.roomId;
    return Card(
      elevation: 5,
      shadowColor: Colors.black,
      color: Colors.greenAccent[100],
      child: SizedBox(
        width: 200,
        height: 350,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              CircleAvatar(
                backgroundColor: Colors.green[500],
                radius: 50,
                child: const CircleAvatar(
                  backgroundImage: NetworkImage(
                      "https://emojiisland.com/cdn/shop/products/Flushed_Face_Emoji_large.png?v=1571606037"),
                  radius: 45,
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              Text(
                playerId,
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.green[900],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              const Text(
                'you can insert the love points here or anything else',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.green,
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              ElevatedButton(
                onPressed: () {
                  // Navigate to another page when the "Chat" button is clicked
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatBox(
                        roomId: widget.roomId,
                        senderId: widget.mainId,
                        receiverId: playerId,
                      ),
                    ),
                  );
                },
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all(Colors.green),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Row(
                    children: [
                      Icon(Icons.chat),
                      Text('Chat'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
