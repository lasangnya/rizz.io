import 'package:flutter/material.dart';
import 'package:rizz/UI/widgets/nameTag.dart';

/// profilePictureName combines a profile picture and a name into a single widget.
/// It is typically used to display a user's avatar alongside their name.
class profilePictureName extends StatelessWidget {
  // The user's name to display below the picture.
  final String name;
  // The ID used to reference the user's avatar image.
  final String avatarID;

  // A constructor that requires the user's name and optionally an avatar ID.
  // If no avatarID is provided, a default value is used.
  const profilePictureName({
    Key? key,
    required this.name,
    this.avatarID = '1', // default avatar ID
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 120.0,
          height: 120.0,
          decoration: BoxDecoration(
            color: const Color(0xFFFFE5E5), // Background color for the circle.
            shape: BoxShape.circle, // Ensures the container is circular.
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1), // Subtle shadow for depth.
                spreadRadius: 5,
                blurRadius: 10,
              ),
            ],
          ),
          child: ClipOval(
            // ClipOval is used to clip the image into a circular shape.
            child: Image.asset(
              'lib/assets/profilepictures/dp$avatarID.png',
              fit: BoxFit
                  .cover, // Ensures the image covers the circle completely.
            ),
          ),
        ),
        // Spacing between the profile picture and the name tag.
        //const SizedBox(height: 8),
        // NameTag widget to display the user's name.
        NameTag(name: name),
      ],
    );
  }
}
