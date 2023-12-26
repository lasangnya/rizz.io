// ignore_for_file: camel_case_types

import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/nameConfirmScreen.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';

class startScreen extends StatelessWidget {
  const startScreen({super.key});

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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Your other widgets go here
            const Center(
              child: SizedBox(
                width: 200,
                height: 100,
                child: Text('Image Placeholder'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                verticalDirection: VerticalDirection.down,
                children: <Widget>[
                  buttonTemplate(
                    text: 'Join',
                    color: const Color(0xFFFFFFFF),
                    textColor: const Color(0xFF445069),
                    onPressed: () {
                      // Action when 'Join' button is pressed
                    },
                  ),
                  const SizedBox(width: 30),
                  buttonTemplate(
                    text: 'Create Room',
                    color: const Color(0xFFFFFFFF),
                    textColor: const Color(0xFF445069),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const nameConfirmScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
