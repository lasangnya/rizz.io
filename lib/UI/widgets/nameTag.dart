import 'package:flutter/material.dart';

/// NameTag is a simple widget that creates a styled box containing a text label.
/// It's typically used to display names or short text in a visually distinct manner.
class NameTag extends StatelessWidget {
  // The text content to display inside the name tag.
  final String name;

  const NameTag({
    Key? key,
    required this.name,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100, // Fixed width for the name tag to maintain a consistent size.
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 8.0,
        ), // Padding to ensure the text doesn't touch the edges of the container.
        decoration: BoxDecoration(
          color: const Color(0xFF756AB6), // Background color of the name tag.
          borderRadius:
              BorderRadius.circular(20.0), // Rounded corners for a smooth look.
          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withOpacity(0.1), // Shadow color with transparency.
              spreadRadius: 1, // Extent of shadow spread.
              blurRadius: 3, // Blur effect for the shadow.
              offset: const Offset(0, 1), // Offset for the shadow position.
            ),
          ],
        ),
        child: FittedBox(
          fit: BoxFit
              .scaleDown, // Ensures text shrinks to fit within the container.
          child: Text(
            name,
            style: const TextStyle(
              color: Colors
                  .white, // Text color for contrast against the background.
              fontWeight: FontWeight.normal,
              fontSize: 12.0, // Font size for the text.
            ),
          ),
        ),
      ),
    );
  }
}
