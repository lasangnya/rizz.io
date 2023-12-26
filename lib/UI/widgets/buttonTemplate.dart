// ignore_for_file: file_names, camel_case_types

import 'package:flutter/material.dart';

class buttonTemplate extends StatelessWidget {
  final String text;
  final Color color;
  final Color textColor;
  final double width;
  final double height;
  final double borderRadius;
  final VoidCallback onPressed;

  const buttonTemplate({
    Key? key,
    required this.text,
    required this.color,
    required this.textColor,
    this.width = 180, // Default width if not provided
    this.height = 50, // Default height if not provided
    this.borderRadius = 15.0, // Default roundness if not provided
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        foregroundColor: textColor, backgroundColor: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        fixedSize: Size(width, height), // Fixed width and height
      ),
      child: Text(text),
    );
  }
}
