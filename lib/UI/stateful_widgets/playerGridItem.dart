// New stateful widget for a single player grid item
import 'package:flutter/material.dart';
import 'package:rizz/UI/widgets/profilePictureNameWidget.dart';
import 'package:rizz/db/playerDataManager.dart';

class PlayerGridItem extends StatefulWidget {
  final String playerID;
  final bool isSelected;
  final VoidCallback onTap;

  const PlayerGridItem({
    Key? key,
    required this.playerID,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  _PlayerGridItemState createState() => _PlayerGridItemState();
}

class _PlayerGridItemState extends State<PlayerGridItem> {
  Map<String, dynamic>? playerData; // State variable to store player data

  @override
  void initState() {
    super.initState();
    fetchPlayerData(); // Fetch data on widget initialization
  }

  void fetchPlayerData() async {
    var data = await PlayerDataManager.fetchPlayerData(widget.playerID);
    if (mounted) {
      setState(() => playerData = data); // Update state with fetched data
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Opacity(
        opacity: widget.isSelected ? 0.7 : 1, // Darken if selected
        child: Stack(
          alignment: Alignment.center,
          children: [
            profilePictureName(playerID: widget.playerID),
            Positioned(
              left: 15,
              child: buildPointsContainer(
                playerData?['points'].toString() ?? '-',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildPointsContainer(String points) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        points, // Display the actual points
        style: const TextStyle(color: Colors.white),
      ),
    );
  }
}
