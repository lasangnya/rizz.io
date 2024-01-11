import 'package:flutter/material.dart';
import 'package:rizz/UI/widgets/nameTag.dart';
import 'package:rizz/db/playerDataManager.dart';

class profilePictureName extends StatefulWidget {
  final String playerID; // The unique ID of the player.

  const profilePictureName({Key? key, required this.playerID})
      : super(key: key);

  @override
  _profilePictureNameState createState() {
    return _profilePictureNameState();
  }
}

class _profilePictureNameState extends State<profilePictureName> {
  late Future<Map<String, dynamic>> _futurePlayerData;

  @override
  void initState() {
    super.initState();
    // Fetch player data using PlayerDataManager
    _futurePlayerData = PlayerDataManager.fetchPlayerData(widget.playerID);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _futurePlayerData,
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
