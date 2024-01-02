import 'package:cloud_firestore/cloud_firestore.dart';

class RoomChecker {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Method to check if a room exists in Firestore by the room's 'id' field.
  Future<bool> isRoomExisting(String roomID) async {
    try {
      // Querying the 'rooms' collection for documents where the 'id' field matches the provided roomID.
      final querySnapshot = await _firestore
          .collection('rooms')
          .where('id', isEqualTo: roomID)
          .limit(1)
          .get();

      // Return true if the room exists, false otherwise
      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      // Handling any errors that occur during Firestore access.
      print('Error checking room existence: $e');
      return false;
    }
  }

  // Method to check if the room is full.
  Future<bool> canJoinRoom(String roomID) async {
    try {
      // First, get the room document by the 'id' field.
      final querySnapshot = await _firestore
          .collection('rooms')
          .where('id', isEqualTo: roomID)
          .limit(1)
          .get();

      // If no documents are found, the room doesn't exist.
      if (querySnapshot.docs.isEmpty) {
        print('No room found with ID: $roomID');
        return false;
      }

      // Get the first document (which is our room).
      final roomDocument = querySnapshot.docs.first;

      // Extract the maximum number of players allowed in the room.
      final int maxPlayers = roomDocument.data()?['players'] ?? 0;

      // Then, get the current number of players in the 'players' subcollection.
      final playersSnapshot = await _firestore
          .collection('rooms')
          .doc(roomDocument
              .id) // Use the document ID to reference the correct room document
          .collection('players')
          .get();

      // Count the current number of players.
      final int currentPlayersCount = playersSnapshot.docs.length;

      // Return true if the current number of players is less than the maximum allowed.
      return currentPlayersCount < maxPlayers;
    } catch (e) {
      print('Error checking if room is full: $e');
      // In case of any errors, assume the room is full.
      return false;
    }
  }
}
