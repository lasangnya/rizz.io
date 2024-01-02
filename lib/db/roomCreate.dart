import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:password_generator/src/password_generator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/screens/Room_screen.dart';

class RoomCreate {
  static Future<String> createNewRoom({
    required int selectedNumberOfPlayers,
    required String selectedTimeLimit,
    required int selectedNumberOfRounds,
  }) async {
    // Generate a room code
    final _passwordGenerator = PasswordGenerator(
      length: 4,
      hasCapitalLetters: true,
      hasNumbers: true,
      hasSmallLetters: false,
      hasSymbols: false,
    );

    final firestore = FirebaseFirestore.instance;
    final roomID = _passwordGenerator.generatePassword();

    int countdownTime = countdownTimeCheck(selectedTimeLimit);

    try {
      // Adding the room to a collection in Firestore
      await firestore.collection('rooms').add({
        'countdown': countdownTime,
        'id': roomID,
        'players': selectedNumberOfPlayers,
        'rounds': selectedNumberOfRounds,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error adding room to Firestore: $e');
      throw Exception('Failed to create room');
    }
    return roomID;
  }

  static int countdownTimeCheck(String selectedTimeLimit) {
    switch (selectedTimeLimit) {
      case "30 Seconds":
        return 30;
      case "60 Seconds":
        return 60;
      case "90 Seconds":
        return 90;
      case "120 Seconds":
        return 120;
      default:
        return 30; // Default value
    }
  }
}
