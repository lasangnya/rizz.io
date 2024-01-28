import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AddPlayertoRoom {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Method to add a player to an existing room by searching the room with 'id'
  Future<bool> addPlayerToRoom(
      {required String roomID, required String playerID}) async {
    try {
      // Query to find the room document by 'id'
      QuerySnapshot roomQuery = await _firestore
          .collection('rooms')
          .where('id', isEqualTo: roomID) // Search rooms by 'id'
          .limit(1) // Assuming 'id' is unique, there should only be one match
          .get();

      // If the query is successful and we find at least one document
      if (roomQuery.docs.isNotEmpty) {
        // Reference to the specific room's subcollection of players
        DocumentReference roomDocRef = roomQuery.docs.first.reference;
        CollectionReference playersRef = roomDocRef.collection('players');

        // Add the playerID to the room's players collection
        await playersRef.doc(playerID).set({
          'playerID': playerID,
          'selections_round1': <String>[],
          'ready': false, // Set 'ready' to false
          'chatState': 'init',
          'roundUpdatable': true,
          // Add any additional player info here
        });

        // If the operation is successful, return true
        return true;
      } else {
        // If the room with the given 'id' does not exist, log an error
        if (kDebugMode) {
          print('No room found with id: $roomID');
        }
        return false;
      }
    } catch (e) {
      // If there's an error during the operation, log it and return false
      if (kDebugMode) {
        print('Error adding player to room: $e');
      }
      return false;
    }
  }
}

class AddSelectionstoRoom {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Method to add selected players to an existing player's document in a room
  Future<bool> addPlayerSelectionToRoom(
      {required String roomID,
      required String playerID,
      required List<String> selectedPlayers,
      required int roundNumber}) async {
    try {
      // Query to find the room document by 'id'
      QuerySnapshot roomQuery = await _firestore
          .collection('rooms')
          .where('id', isEqualTo: roomID) // Search rooms by 'id'
          .limit(1) // Assuming 'id' is unique, there should only be one match
          .get();

      // If the query is successful and we find at least one document
      if (roomQuery.docs.isNotEmpty) {
        // Reference to the specific room's subcollection of players
        DocumentReference roomDocRef = roomQuery.docs.first.reference;
        DocumentReference playerDocRef =
            roomDocRef.collection('players').doc(playerID);

        // Update the player's document with the selectedPlayers list
        await playerDocRef.update({
          'round_${roundNumber}_selection':
              selectedPlayers, // Store the selectedPlayers list
        });

        // If the operation is successful, return true
        return true;
      } else {
        // If the room with the given 'id' does not exist, log an error
        if (kDebugMode) {
          print('No room found with id: $roomID');
        }
        return false;
      }
    } catch (e) {
      // If there's an error during the operation, log it and return false
      if (kDebugMode) {
        print('Error updating players selections in room: $e');
      }
      return false;
    }
  }
}

class RemovePlayerFromRoom {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Method to add a player to an existing room by searching the room with 'id'
  Future<bool> removePlayerFromRoom(
      {required String roomID, required String playerID}) async {
    try {
      // Query to find the room document by 'id'
      QuerySnapshot roomQuery = await _firestore
          .collection('rooms')
          .where('id', isEqualTo: roomID) // Search rooms by 'id'
          .limit(1) // Assuming 'id' is unique, there should only be one match
          .get();

      // Check if the query is successful and we find at least one document
      if (roomQuery.docs.isNotEmpty) {
        // Reference to the specific room's document
        DocumentReference roomDocRef = roomQuery.docs.first.reference;
        // Reference to the specific room's subcollection of players
        CollectionReference playersRef = roomDocRef.collection('players');

        // Remove the playerID from the room's players collection
        await playersRef.doc(playerID).delete();

        // If the operation is successful, you can optionally return true or handle it accordingly
        return true;
      } else {
        // If the room with the given 'id' does not exist, log an error
        if (kDebugMode) {
          print('No room found with id: $roomID');
        }
        return false;
      }
    } catch (e) {
      // If there's an error during the operation, log it and return false
      if (kDebugMode) {
        print('Error removing player from the room: $e');
      }
      return false;
    }
  }
}

class SetChatState {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /////////////////////IMPORTANT/////////////////////////////////
  ///works with three chat states
  ///-----init---open---close------/////////////////////////////

  // Method to add selected players to an existing player's document in a room
  Future<bool> setChatState(
      {required String roomID,
      required String playerID,
      required String chatState}) async {
    try {
      // Query to find the room document by 'id'
      QuerySnapshot roomQuery = await _firestore
          .collection('rooms')
          .where('id', isEqualTo: roomID) // Search rooms by 'id'
          .limit(1) // Assuming 'id' is unique, there should only be one match
          .get();

      // If the query is successful and we find at least one document
      if (roomQuery.docs.isNotEmpty) {
        // Reference to the specific room's subcollection of players
        DocumentReference roomDocRef = roomQuery.docs.first.reference;
        DocumentReference playerDocRef =
            roomDocRef.collection('players').doc(playerID);

        // Update the player's document with the selectedPlayers list
        await playerDocRef.update({
          'chatState': chatState, // Store the selectedPlayers list
        });

        // If the operation is successful, return true
        return true;
      } else {
        // If the room with the given 'id' does not exist, log an error
        if (kDebugMode) {
          print('No room found with id: $roomID');
        }
        return false;
      }
    } catch (e) {
      // If there's an error during the operation, log it and return false
      if (kDebugMode) {
        print('Error updating players selections in room: $e');
      }
      return false;
    }
  }
}

class ChatStateListener {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late StreamSubscription<QuerySnapshot> _chatCommencedSubscription;

  // Changing the callback function to accept a String
  Function(String)? onChatStateChanged;

  // Constructor to start listening to a specific player in a room
  ChatStateListener(String roomID, String playerID, this.onChatStateChanged) {
    _startListening(roomID, playerID);
  }

  void _startListening(String roomID, String playerID) {
    _chatCommencedSubscription = _firestore
        .collection('rooms')
        .where('id', isEqualTo: roomID)
        .limit(1)
        .snapshots()
        .listen((querySnapshot) {
      if (querySnapshot.docs.isNotEmpty) {
        var roomDoc = querySnapshot.docs.first;
        // Listen to changes in the player's document
        roomDoc.reference
            .collection('players')
            .doc(playerID)
            .snapshots()
            .listen((playerSnapshot) {
          if (playerSnapshot.exists) {
            String chatState = playerSnapshot.data()?['chatState'] ?? 'init';
            // Invoke the callback function with the new value
            if (onChatStateChanged != null) {
              onChatStateChanged!(chatState);
            }
          }
        });
      }
    });
  }

  // Call this method to stop listening to changes
  void dispose() {
    _chatCommencedSubscription.cancel();
  }
}

/////////////////////////////////////////////round state update
class UpdateRoundState {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /////////////////////IMPORTANT/////////////////////////////////
  ///works with three chat states
  ///-----none---round (current round) to (new round)---/////////////////////////////

  // Method to add selected players to an existing player's document in a room
  Future<bool> updateRoundState(
      {required String roomID,
      required String playerID,
      required bool roundUpdatable}) async {
    try {
      // Query to find the room document by 'id'
      QuerySnapshot roomQuery = await _firestore
          .collection('rooms')
          .where('id', isEqualTo: roomID) // Search rooms by 'id'
          .limit(1) // Assuming 'id' is unique, there should only be one match
          .get();

      // If the query is successful and we find at least one document
      if (roomQuery.docs.isNotEmpty) {
        // Reference to the specific room's subcollection of players
        DocumentReference roomDocRef = roomQuery.docs.first.reference;
        DocumentReference playerDocRef =
            roomDocRef.collection('players').doc(playerID);

        // Update the player's document with the selectedPlayers list
        await playerDocRef.update({
          'roundUpdatable': roundUpdatable, // Store the selectedPlayers list
        });

        // If the operation is successful, return true
        return true;
      } else {
        // If the room with the given 'id' does not exist, log an error
        if (kDebugMode) {
          print('No room found with id: $roomID');
        }
        return false;
      }
    } catch (e) {
      // If there's an error during the operation, log it and return false
      if (kDebugMode) {
        print('Error updating players selections in room: $e');
      }
      return false;
    }
  }
}

class CheckRoundUpdatable {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Method to check if the round is updatable for all players in a room
  Future<bool> isRoundUpdatableForAll({required String roomID}) async {
    try {
      // Query to find the room document by 'id'
      QuerySnapshot roomQuery = await _firestore
          .collection('rooms')
          .where('id', isEqualTo: roomID) // Search rooms by 'id'
          .limit(1) // Assuming 'id' is unique, there should only be one match
          .get();

      // If the query is successful and we find at least one document
      if (roomQuery.docs.isNotEmpty) {
        // Reference to the specific room's subcollection of players
        DocumentReference roomDocRef = roomQuery.docs.first.reference;

        // Retrieve all players in the room
        QuerySnapshot playersSnapshot =
            await roomDocRef.collection('players').get();

        // Check each player's 'roundUpdatable' status
        for (var playerDoc in playersSnapshot.docs) {
          var data = playerDoc.data();
          if (data is Map<String, dynamic>) {
            bool roundUpdatable = data['roundUpdatable'] ?? true;

            // If any player has 'roundUpdatable' as false, return false
            if (!roundUpdatable) {
              return false;
            }
          } else {
            // If data is not a Map, log an error or handle as appropriate
            if (kDebugMode) {
              print('Data is not a Map for player: ${playerDoc.id}');
            }
          }
        }

        // If none of the players have 'roundUpdatable' as false, return true
        return true;
      } else {
        // If the room with the given 'id' does not exist, log an error
        if (kDebugMode) {
          print('No room found with id: $roomID');
        }
        return false;
      }
    } catch (e) {
      // If there's an error during the operation, log it and return false
      if (kDebugMode) {
        print('Error checking round updatable status: $e');
      }
      return false;
    }
  }
}
