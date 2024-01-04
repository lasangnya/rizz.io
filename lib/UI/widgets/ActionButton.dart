import 'package:flutter/material.dart';

/// ActionButton is a custom button widget used in the application.
/// It displays either a heart or broken heart image based on the [heart] flag.
class ActionButton extends StatelessWidget {
  // Determines which icon to display (true for heart, false for broken heart).
  final bool heart;
  // Width of the button, defaults to 200 if not provided.
  final double width;
  // Height of the button, defaults to 100 if not provided.
  final double height;
  // Border radius of the button, defaults to 10.0 if not provided.
  final double borderRadius;
  // Callback function to be executed when the button is pressed.
  final VoidCallback onPressed;

  const ActionButton({
    Key? key,
    required this.heart,
    this.width = 100, // Default width if not provided
    this.height = 60, // Default height if not provided
    this.borderRadius = 10.0, // Default roundness if not provided
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // The ElevatedButton widget is used to create a custom styled button.
    return ElevatedButton(
      onPressed: onPressed, // Executes the provided onPressed function.
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFFFE5E5), // Sets the button color.
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
              borderRadius), // Sets the button shape and border radius.
        ),
        fixedSize: Size(width, height), // Sets a fixed size for the button.
      ),
      child: Padding(
        padding:
            const EdgeInsets.all(10.0), // Adjust the padding value as needed
        child: Image.asset(
          heart
              ? 'lib/assets/images/heart.png'
              : 'lib/assets/images/bheart.png',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
