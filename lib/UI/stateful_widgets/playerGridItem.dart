// New stateful widget for a single player grid item
import 'package:flutter/material.dart';
import 'package:rizz/UI/widgets/profilePictureNameWidget.dart';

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
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Opacity(
        opacity: widget.isSelected ? 0.7 : 1, // Darken if selected
        child: profilePictureName(playerID: widget.playerID),
      ),
    );
  }
}
