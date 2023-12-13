import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/db/firebase_options.dart';
import 'screens/playerCreate.dart';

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
    return MaterialApp(
      title: 'Your App Title',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Your App Bar Title'),
        ),
        body: const Center(
          child: NameInputWidget(), // Using the NameInputWidget here
        ),
      ),
    );
  }
}

