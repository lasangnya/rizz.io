import 'package:flutter/material.dart';

/// profilePicture is a widget to display a circular profile picture.
/// It accepts an AvatarID which corresponds to the image asset name.
class profilePicture extends StatelessWidget {
  // AvatarID is used to determine which image to display.
  // A default value '1' is used if no specific AvatarID is provided.
  final String AvatarID;

  const profilePicture({
    Key? key,
    this.AvatarID = '1', // Default avatar ID
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200.0, // Width of the container
      height: 200.0, // Height of the container
      decoration: BoxDecoration(
        color: const Color(0xFFFFE5E5), // Background color of the circle
        shape: BoxShape.circle, // Shape of the container to be circular
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1), // Light shadow for depth
            spreadRadius: 5,
            blurRadius: 10,
          ),
        ],
      ),
      child: ClipOval(
        // ClipOval is used to clip the image into a circular shape
        child: Image.asset(
          'lib/assets/profilepictures/dp$AvatarID.png', // Path to the image asset
          fit: BoxFit.cover, // Ensures the image covers the circle completely
        ),
      ),
    );
  }
}
