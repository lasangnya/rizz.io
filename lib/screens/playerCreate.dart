import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:password_generator/password_generator.dart';

// A utility class for handling player input and adding data to Firestore.
class PlayerCreateHandler {
  // A static method that adds a player to the Firestore database.
  // It takes the player's name and avatar ID as parameters.
  static Future<String> addPlayerToFirestore({
    required String playerName,
    required String avatarID,
  }) async {
    // Initializing a password generator with specific criteria.
    final _passwordGenerator = PasswordGenerator(
      length: 4,
      hasCapitalLetters: false,
      hasNumbers: true,
      hasSmallLetters: false,
      hasSymbols: false,
    );

    // Generating a player ID using the password generator.
    String? playerTAG = _passwordGenerator.generatePassword();
    // Concatenating the playerName with playerID, if playerName is not empty.
    String playerID = playerName.isNotEmpty ? playerName + playerTAG : "";

    // Creating a reference to the Firestore instance.
    final firestore = FirebaseFirestore.instance;

    try {
      // Adding the player data to the 'players' collection in Firestore.
      await firestore.collection('players').add({
        'id': playerID, // Storing the generated player ID.
        'name': playerName, // Storing the concatenated player name.
        'avatarID': avatarID,
        'accessory': 0, // Temporary test value for accessory.
        'faceEmoji': 0, // Temporary test value for face emoji.
        'shadeColor': 0, // Temporary test value for shade color.
        'points': 0,
        'timestamp':
            FieldValue.serverTimestamp(), // Adding a server-side timestamp.
      });

      // Optional debug message to confirm successful Firestore write.
      if (kDebugMode) {
        print(
            'Player added to Firestore: $playerName , with $playerID ID, 0 accessory Type, 0 face emoji Type and 0 shade color Type at ${FieldValue.serverTimestamp()}');
      }
    } catch (e) {
      // Handling any errors that occur during Firestore write.
      if (kDebugMode) {
        print('Error adding name to Firestore: $e');
      }
    }
    return playerID;
  }
}
