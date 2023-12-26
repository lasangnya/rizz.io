// ignore_for_file: camel_case_types

import 'package:flutter/material.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/UI/widgets/profilePictureName.dart';
import 'package:rizz/UI/screens/roomConfigurationScreen.dart';

class nameConfirmScreen extends StatelessWidget {
  const nameConfirmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFE5E5), // Start color of the gradient
              Color(0xFFFFFFFF), // End color of the gradient
            ],
          ),
        ),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            const profilePictureName(name: "Player"),
            const SizedBox(height: 20),
            const TextField(
              maxLength: 10,
              decoration: InputDecoration(
                labelText: 'Enter Your Name',
                filled: true,
                fillColor: Color(0xFFFFFFFF),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(15))),
              ),
            ),
            const SizedBox(height: 20), // Spacing between textbox and button
            buttonTemplate(
              text: 'Confirm',
              color: const Color(0xFFFFFFFF),
              textColor: const Color(0xFF445069),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const RoomConfigurationScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
