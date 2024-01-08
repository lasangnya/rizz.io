import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/UI/widgets/nameTag.dart';

class profilePictureName extends StatefulWidget {
  final String playerID; // The unique ID of the player.

  const profilePictureName({Key? key, required this.playerID})
      : super(key: key);

  @override
  _profilePictureNameState createState() => _profilePictureNameState();
}

class _profilePictureNameState extends State<profilePictureName> {
  Future<Map<String, dynamic>> fetchPlayerData() async {
    final firestore = FirebaseFirestore.instance;
    // We will search players by 'id' field instead of document ID.
    final querySnapshot = await firestore
        .collection('players')
        .where('id', isEqualTo: widget.playerID)
        .limit(1)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      return querySnapshot.docs.first
          .data(); // Return the data of the first document found.
    } else {
      //if no data found
      return {
        'name': 'N/A',
        'avatarID': '8',
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: fetchPlayerData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }

        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }

        if (!snapshot.hasData) {
          return const Text('No player data available');
        }

        final playerData = snapshot.data!;
        final playerName = playerData['name'] as String? ?? 'N/A';
        final avatarID = playerData['avatarID'] as String? ?? '1';
        //final playerPoints = playerData['points'] as int ?? 0;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80.0,
              height: 80.0,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE5E5),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 5,
                    blurRadius: 10,
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  // Assuming avatarID is a URL or path to the image.
                  'lib/assets/profilepictures/dp$avatarID.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            //const SizedBox(height: 8),
            NameTag(name: playerName),
          ],
        );
      },
    );
  }
}
