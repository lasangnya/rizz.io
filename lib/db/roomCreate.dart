import 'package:password_generator/src/password_generator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/db/roomCheck.dart';

class RoomCreate {
  static Future<String> createNewRoom({
    required int selectedNumberOfPlayers,
    required String selectedTimeLimit,
    required int selectedNumberOfRounds,
  }) async {
    final firestore = FirebaseFirestore.instance;

    // Generate a room code
    final passwordGenerator = PasswordGenerator(
      length: 4,
      hasCapitalLetters: true,
      hasNumbers: true,
      hasSmallLetters: false,
      hasSymbols: false,
    );

    int countdownTime = countdownTimeCheck(selectedTimeLimit);

    String roomID = passwordGenerator.generatePassword();
    bool roomExist = await RoomChecker().isRoomExisting(roomID);

    // Keep generating new room IDs until a unique one is found
    while (roomExist) {
      roomID = passwordGenerator.generatePassword();
      roomExist = await RoomChecker().isRoomExisting(roomID);
    }

    try {
      // Adding the room to a collection in Firestore
      await firestore.collection('rooms').add({
        'connections': <String>[],
        'countdown': countdownTime,
        'id': roomID,
        'players': selectedNumberOfPlayers,
        'rounds': selectedNumberOfRounds,
        'timestamp': FieldValue.serverTimestamp(),
        'roundNumber': 1,
        'roundCommenced': false,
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
