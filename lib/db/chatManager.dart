import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class ChatManager {
//------------------------------------------------------------------------------
// Check and Sort State

// Function to check if all players in the room are ready

  Future<bool> areAllPlayersReady(String roomID) async {
    try {
      // Query to find the room document by 'id'
      QuerySnapshot roomQuery = await FirebaseFirestore.instance
          .collection('rooms')
          .where('id', isEqualTo: roomID)
          .limit(1)
          .get();

      if (roomQuery.docs.isNotEmpty) {
        DocumentReference roomDocRef = roomQuery.docs.first.reference;
        QuerySnapshot playersQuery = await roomDocRef
            .collection('players')
            .where('ready', isEqualTo: false)
            .limit(1)
            .get();

        // If there are no players with 'ready' set to false, all players are ready
        return playersQuery.docs.isEmpty;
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
        print('Error checking player readiness: $e');
      }
      return false;
    }
  }

//if all players in the room are ready, sort global connections
  Future<List<String>> sortGlobalConnections(
      String ref, String field, String value) async {
    CollectionReference<Map<String, dynamic>> collectionRef =
        FirebaseFirestore.instance.collection(ref);

    QuerySnapshot<Map<String, dynamic>> querySnapshot =
        await collectionRef.where(field, isEqualTo: value).get();

    DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
        querySnapshot.docs.first;

//Retrieve the global set and the local connections to it
    List<dynamic> connectionsData =
        documentSnapshot.data()?['connections'] ?? [];
    List<String> globalConnections = List<String>.from(connectionsData);

    globalConnections = sortConnectionsByPlayerAppearances(globalConnections);
//sortGlobal
// Update the connections field with the global connections
    await documentSnapshot.reference.update({'connections': globalConnections});
    return globalConnections;
  }

// Count the number of appearances for each player ID in the given connections
  Map<String, int> countPlayerAppearances(List<String> globalConnections) {
    // Initialize an empty map to store player appearances
    Map<String, int> playerAppearances = {};

    // Iterate through each connection in the globalConnections list
    for (String connection in globalConnections) {
      // Split the connection string into individual player IDs
      List<String> players = connection.split('_');

      // Increment the count for each player ID in the connection
      for (String player in players) {
        if (playerAppearances.containsKey(player)) {
          playerAppearances[player] = playerAppearances[player]! + 1;
        } else {
          playerAppearances[player] = 1;
        }
      }
    }

    // Return the map containing player IDs and their respective appearance counts
    return playerAppearances;
  }

// Sort the globalConnections list based on player appearances
  List<String> sortConnectionsByPlayerAppearances(
      List<String> globalConnections) {
    // Get the player appearances map using the countPlayerAppearances method
    Map<String, int> playerAppearances =
        countPlayerAppearances(globalConnections);

    // Sort the globalConnections list based on player appearances
    globalConnections.sort((a, b) {
      int appearancesA = a
          .split('_')
          .fold(0, (sum, player) => sum + playerAppearances[player]!);
      int appearancesB = b
          .split('_')
          .fold(0, (sum, player) => sum + playerAppearances[player]!);
      return appearancesB.compareTo(appearancesA);
    });

    return globalConnections;
  }

//------------------------------------------------------------------------------
// after all player's are ready State

// Function to set the list of string connections for the player from the global list
  Future<void> setPlayerConnections({
    required String roomID,
    required String playerID,
    required List<String> connections,
  }) async {
    try {
      // Query to find the room document by 'id'
      QuerySnapshot roomQuery = await FirebaseFirestore.instance
          .collection('rooms')
          .where('id', isEqualTo: roomID)
          .limit(1)
          .get();

      if (roomQuery.docs.isNotEmpty) {
        DocumentReference roomDocRef = roomQuery.docs.first.reference;
        CollectionReference playersRef = roomDocRef.collection('players');

        // Filter connections to include only strings containing the player's ID
        List<String> localConnections = connections
            .where((connection) => connection.contains(playerID))
            .toList();

        // Set the list of filtered connections for the player
        await playersRef.doc(playerID).update({
          'connections': localConnections,
        });
      } else {
        // If the room with the given 'id' does not exist, log an error
        if (kDebugMode) {
          print('No room found with id: $roomID');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('No room found with id: $roomID');
      }
      // If there's an error during the operation, log it
    }
  }

  // Function to set the player's ready state
  Future<void> setPlayerReadyState({
    required String roomID,
    required String playerID,
    required bool ready,
  }) async {
    try {
      // Query to find the room document by 'id'
      QuerySnapshot roomQuery = await FirebaseFirestore.instance
          .collection('rooms')
          .where('id', isEqualTo: roomID)
          .limit(1)
          .get();

      if (roomQuery.docs.isNotEmpty) {
        DocumentReference roomDocRef = roomQuery.docs.first.reference;
        CollectionReference playersRef = roomDocRef.collection('players');

        // Set the Ready State for the player
        await playersRef.doc(playerID).update({
          'ready': ready,
        });
      } else {
        // If the room with the given 'id' does not exist, log an error
        if (kDebugMode) {
          print('No room found with id: $roomID');
        }
      }
    } catch (e) {
      // If there's an error during the operation, log it
      if (kDebugMode) {
        print('Error setting player Ready State: $e');
      }
    }
  }

  Future<List<String>> getPlayerConnections({
    required String roomID,
    required String playerID,
  }) async {
    try {
      // Query to find the room document by 'id'
      QuerySnapshot roomQuery = await FirebaseFirestore.instance
          .collection('rooms')
          .where('id', isEqualTo: roomID)
          .limit(1)
          .get();

      if (roomQuery.docs.isNotEmpty) {
        DocumentReference roomDocRef = roomQuery.docs.first.reference;
        CollectionReference playersRef = roomDocRef.collection('players');

        // Retrieve the player's document
        DocumentSnapshot playerDoc = await playersRef.doc(playerID).get();

        if (playerDoc.exists) {
          // Retrieve and return the player's connections
          List<String> connections =
              List<String>.from(playerDoc['connections']);
          return connections;
        } else {
          // If the player document does not exist, log an error
          if (kDebugMode) {
            print('No player found with id: $playerID');
          }
          return [];
        }
      } else {
        // If the room with the given 'id' does not exist, log an error
        if (kDebugMode) {
          print('No room found with id: $roomID');
        }
        return [];
      }
    } catch (e) {
      // If there's an error during the operation, log it
      if (kDebugMode) {
        print('Error getting player connections: $e');
      }
      return [];
    }
  }

  /* Future<String?> getPreferredConnection({
    required String roomID,
    required String playerID,
  }) async {
    try {
      List<String> connections =
          await getPlayerConnections(roomID: roomID, playerID: playerID);

      // Filter connections where the player is the sender
      List<String> senderConnections = connections
          .where((connection) => connection.startsWith('${playerID}_'))
          .toList();

      Map<String, int> playerAppearances =
          countPlayerAppearances(senderConnections);
      String? preferredReceiver;
      int leastAppearances = -1;

      for (String connection in senderConnections) {
        String otherPlayerID = connection.split('_')[1];
        bool isOtherPlayerReady =
            await isPlayerReady(roomID: roomID, playerID: otherPlayerID);

        if (isOtherPlayerReady) {
          int appearances = playerAppearances[otherPlayerID] ?? 0;
          if (leastAppearances == -1 || appearances < leastAppearances) {
            preferredReceiver = otherPlayerID;
            leastAppearances = appearances;
          }
        }
      }

      return preferredReceiver;
    } catch (e) {
      if (kDebugMode) {
        print('Error finding preferred connection: $e');
      }
      return null;
    }
  }

  Future<bool> isPlayerReady({
    required String roomID,
    required String playerID,
  }) async {
    try {
      // Query to find the room document by 'id'
      QuerySnapshot roomQuery = await FirebaseFirestore.instance
          .collection('rooms')
          .where('id', isEqualTo: roomID)
          .limit(1)
          .get();

      if (roomQuery.docs.isNotEmpty) {
        DocumentReference roomDocRef = roomQuery.docs.first.reference;
        CollectionReference playersRef = roomDocRef.collection('players');

        // Get the player document
        DocumentSnapshot playerDoc = await playersRef.doc(playerID).get();

        if (playerDoc.exists) {
          // Return the 'ready' state of the player
          return playerDoc['ready'] ?? false;
        } else {
          // Player not found, return false
          if (kDebugMode) {
            print('Player not found with id: $playerID');
          }
          return false;
        }
      } else {
        // Room not found, return false
        if (kDebugMode) {
          print('No room found with id: $roomID');
        }
        return false;
      }
    } catch (e) {
      // If there's an error during the operation, log it and return false
      if (kDebugMode) {
        print('Error checking player Ready State: $e');
      }
      return false;
    }
  }*/
}
