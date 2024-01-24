import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/UI/screens/chat/chatScreen.dart';
import 'package:rizz/UI/screens/chatroom/chatRoomScreen.dart';
import 'package:rizz/UI/screens/leaderboard/leaderboardScreen.dart';
import 'package:rizz/UI/screens/start/lobbyScreen.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/db/firebase_options.dart';
//import 'package:rizz/screens/FileSharing.dart';
import 'package:rizz/screens/chatSelection.dart';
import 'db/chatbox.dart';
import 'screens/DbTest.dart';
import 'screens/playerCreate.dart';
import 'screens/Room_screen.dart';
import 'screens/timer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.web,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          //child: startScreen(),
          //PlayerInputWidget(),
          //RoomInputWidget(),
          //RoomScreen(ID: 'All rooms info',),
          //ChatBox(roomId: 'VT29',senderId: '1064',receiverId: '7234'),
          //FileSharing(ID: 'VT29'),
          //child: LobbyScreen(playerID: 'Las4290', roomID: 'VT29'),
          //chatSelection(roomId: 'VT29', mainId: '7234', playersIds: ['1064', '2488', '7475', '7234', '4834']),
          child: ChatRoomScreen(roomID: 'VT29', playerID: 'Las4290', roundNumber: 1),
          //child: ChatScreen( roomID: '1BO6', senderID: 'TestTest7104',  receiverID: 'TestTest7104',),
          //child: ChatRoomScreen(roomID: 'VT29', playerID: 'Las4290', roundNumber: 1),
          //child: ChatScreen(
          //roomID: 'IZER',
          //senderID: 'Lad9129',
          //receiverID: 'ujuj6661',
          //),
        ),
      ),
    );
  }
}
