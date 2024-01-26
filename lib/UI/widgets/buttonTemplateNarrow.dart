// ignore_for_file: file_names, camel_case_types

import 'package:flutter/material.dart';

/// buttonTemplate is a reusable button widget used throughout the application.
/// It allows for customization of text, color, size, and shape.
class buttonTemplateNarrow extends StatelessWidget {
  // Text displayed on the button.
  final String text;
  // Background color of the button.
  final Color color;
  // Text color of the button.
  final Color textColor;
  // Width of the button, defaults to 180 if not provided.
  final double width;
  // Height of the button, defaults to 50 if not provided.
  final double height;
  // Border radius of the button, defaults to 15.0 if not provided.
  final double borderRadius;
  // Callback function executed when the button is pressed.
  final VoidCallback onPressed;

  const buttonTemplateNarrow({
    Key? key,
    required this.text,
    required this.color,
    required this.textColor,
    this.width = 120, // Default width if not provided.
    this.height = 50, // Default height if not provided.
    this.borderRadius = 15.0, // Default roundness if not provided.
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // The ElevatedButton widget is used to create a styled button.
    return ElevatedButton(
      onPressed:
          onPressed, // Executes the provided onPressed function when the button is pressed.
      style: ElevatedButton.styleFrom(
        foregroundColor: textColor, // Sets the text color of the button.
        backgroundColor: color, // Sets the background color of the button.
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
              borderRadius), // Sets the button shape and border radius.
        ),
        fixedSize: Size(width, height), // Sets a fixed size for the button.
      ),
      child: Text(text), // Displays the text on the button.
    );
  }
}
