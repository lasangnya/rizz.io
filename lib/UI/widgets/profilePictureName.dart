// ignore_for_file: camel_case_types

import 'package:flutter/material.dart';
import 'package:rizz/UI/widgets/nameTag.dart';

class profilePictureName extends StatelessWidget {
  final String name;
  final String initials; // Assuming you want to show initials inside the circle

  const profilePictureName({
    Key? key,
    required this.name,
    this.initials = '', // default initials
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
            color: const Color(0xFFFFE5E5), // Background color of the circle
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 5,
                blurRadius: 10,
              ),
            ],
          ),
          child: Center(
            child: Text(
              initials,
              style: const TextStyle(
                fontSize: 50.0, // Adjust the size to fit your design
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        //const SizedBox(height: 8), // Spacing between circle and name
        NameTag(name: name)
      ],
    );
  }
}
