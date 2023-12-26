// ignore_for_file: file_names

import 'package:flutter/material.dart';

class NameTag extends StatelessWidget {
  final String name;

  const NameTag({
    Key? key,
    required this.name,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100, // Fixed width for the name tag
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 8.0,
        ), // To give some padding inside the box
        decoration: BoxDecoration(
          color: const Color(0xFF756AB6), // The box's background color
          borderRadius:
              BorderRadius.circular(20.0), // The rounded corners of the box
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 3,
              offset: const Offset(0, 1), // changes position of shadow
            ),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown, // Ensure the text scales down if it's too long
          child: Text(
            name,
            style: const TextStyle(
              color: Colors.white, // The text color
              fontWeight: FontWeight.normal,
              fontSize: 12.0, // The font size of the text
            ),
          ),
        ),
      ),
    );
  }
}
