import 'package:cloud_firestore/cloud_firestore.dart';

class PlayerDataManager {
  static final _cache = <String, Map<String, dynamic>>{};

  static Future<Map<String, dynamic>> fetchPlayerData(String playerID) async {
    // Check if data is in cache
    if (_cache.containsKey(playerID)) {
      return _cache[playerID]!;
    }

    // If not, fetch from Firestore
    final firestore = FirebaseFirestore.instance;
    final querySnapshot = await firestore
        .collection('players')
        .where('id', isEqualTo: playerID)
        .limit(1)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      // Cache the data
      _cache[playerID] = querySnapshot.docs.first.data();
      return _cache[playerID]!;
    } else {
      return {'name': 'N/A', 'avatarID': '8', 'points': '-'};
    }
  }
}
