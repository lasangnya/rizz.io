import 'package:flutter/material.dart';

class ActionButton extends StatelessWidget {
  final bool heart;
  final double width;
  final double height;
  final double borderRadius;
  final VoidCallback onPressed;

  const ActionButton({
    Key? key,
    required this.heart,
    this.width = 200, // Default width if not provided
    this.height = 100, // Default height if not provided
    this.borderRadius = 10.0, // Default roundness if not provided
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFFFE5E5), // Button color
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        fixedSize: Size(width, height), // Fixed width and height
      ),
      child: Text(
        heart ? 'Heart' : 'Heart Break', // Use your asset image paths
        style: const TextStyle(color: Color(0xFFAC87C5)),
      ),
    );
  }
}
