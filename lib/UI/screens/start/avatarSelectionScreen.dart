import 'package:flutter/material.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/UI/widgets/profilePictureWidget.dart';

class AvatarSelectionScreen extends StatefulWidget {
  const AvatarSelectionScreen({super.key});

  @override
  _AvatarSelectionScreenState createState() => _AvatarSelectionScreenState();
}

class _AvatarSelectionScreenState extends State<AvatarSelectionScreen> {
  int selectedAvatar = 1; // Default selected avatar

  void _confirmAndReturn() {
    Navigator.pop(context, selectedAvatar); // Pass the selected avatar back
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE5E5), Color(0xFFFFFFFF)],
        ),
      ),
      child: Column(
        children: [
          // Display avatar options in a grid view
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(50.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, // 3 items per row
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
              ),
              itemCount: 7, // We have 7 avatars
              itemBuilder: (BuildContext context, int index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedAvatar = index + 1; // Update selected avatar
                    });
                  },
                  child: profilePicture(
                    AvatarID: '${index + 1}',
                  ),
                );
              },
            ),
          ),
          // Display the selected avatar
          profilePicture(
            AvatarID: '$selectedAvatar',
          ),
          const SizedBox(height: 30), // Provide some spacing
          // Add button to confirm the selection
          buttonTemplate(
              text: 'Change',
              color: const Color(0xFFFFFFFF),
              textColor: const Color(0xFF445069),
              onPressed:
                  _confirmAndReturn //call return method after pressing change button
              ),
          const SizedBox(height: 32.0), // Provide some spacing at the bottom
        ],
      ),
    ));
  }
}
