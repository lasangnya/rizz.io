import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:rizz/UI/screens/leaderboard/leaderboardScreen.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/db/firebase_options.dart';
//import 'package:rizz/screens/FileSharing.dart';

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
          child: startScreen(),
        ),
      ),
    );
  }
}
