import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class CheckSelections {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<bool> isSenderInRounds({
    required String roomID,
    required String selectioOwner,
    required String checkID,
    required List<int> rounds, // List of rounds to check
  }) async {
    try {
      // Fetch the room document
      QuerySnapshot roomQuery = await _firestore
          .collection('rooms')
          .where('id', isEqualTo: roomID)
          .limit(1)
          .get();

      if (roomQuery.docs.isEmpty) {
        print('No room found with id: $roomID');
        return false;
      }

      // Fetch the player document
      DocumentReference playerDocRef = roomQuery.docs.first.reference
          .collection('players')
          .doc(selectioOwner);

      DocumentSnapshot playerDoc = await playerDocRef.get();
      Map<String, dynamic>? playerData =
          playerDoc.data() as Map<String, dynamic>?;

      // Check if senderID is in the selection lists for the specified rounds
      for (int round in rounds) {
        List<String>? selections =
            playerData?['round_${round}_selection']?.cast<String>();
        bool isInRound = selections?.contains(checkID) ?? false;
        if (!isInRound) {
          // If senderID is not in any one of the specified rounds, return false
          return false;
        }
      }

      // senderID is in all specified rounds
      return true;
    } catch (e) {
      print('Error checking selections: $e');
      return false;
    }
  }
}
