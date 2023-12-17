import 'dart:ffi';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:password_generator/src/password_generator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/screens/Room_screen.dart';


class PlayerInputWidget extends StatefulWidget {
  const PlayerInputWidget({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _PlayerInputWidgetState createState() => _PlayerInputWidgetState();
}

class _PlayerInputWidgetState extends State<PlayerInputWidget> {
  final _passwordGenerator = PasswordGenerator(
    length: 4,
    hasCapitalLetters: false,
    hasNumbers: true,
    hasSmallLetters: false,
    hasSymbols: false,
  );

  String? playerID;

  _PlayerInputWidgetState() {
    playerID = _passwordGenerator.generatePassword();
  }


  final TextEditingController _nameController = TextEditingController();
  // A TextEditingController to keep track of the text in the text field.

  // Overriding the dispose method to clean up the controller when the widget is removed
  // from the widget tree to prevent memory leak.
  @override
  void dispose() {
    //DOESNT WORK CORRECTLY
    _nameController.dispose();
    super.dispose();
  }

  // Function that will be called when the 'Confirm' button is pressed.
  void _onConfirm() async {
    var enteredName = _nameController.text.trim(); // Retrieving and trimming the text

    if (enteredName.isEmpty) {
      enteredName = "Guest#$playerID";
    }

    if (enteredName.isNotEmpty) {
      // Reference to Firestore
      final firestore = FirebaseFirestore.instance;

      try {
        // Adding the name to a collection in Firestore
        await firestore.collection('players').add({
          'accessory' : 0, //TEMP TEST VALUE
          'faceEmoji' : 0, //TEMP TEST VALUE
          'id' : playerID, // Storing Generated ID
          'name': enteredName, // Storing the entered name
          'shadeColor' : 0, //TEMP TEST VALUE
          'timestamp': FieldValue.serverTimestamp(), // Optional: adding a timestamp
        });

        // Optional: Show a success message or perform other actions upon successful write
        if (kDebugMode) {
          print('Player added to Firestore: $enteredName , with $playerID ID, 0 accessory Type, 0 face emoji Type and 0 shade color Type at ${FieldValue.serverTimestamp()}');
        }

        //dispose(); DOESNT WORK CORRECTLY
      } catch (e) {
        // Handle any errors here
        if (kDebugMode) {
          print('Error adding name to Firestore: $e');
        }
      }
    } else {
      // Handle the case where the text field is empty
      if (kDebugMode) {
        print('Name field is empty');
      }
    }
  }

  // The build method of the widget. This is what describes how the UI of the widget looks.
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        // The text field where the user can enter their name.
        TextFormField(
          controller:
          _nameController, // Linking the text field to the controller.
          decoration: const InputDecoration(
            labelText:
            'Enter your name', // Placeholder text for the text field.
            border:
            OutlineInputBorder(), // Adding an outline border to the text field.
          ),
        ),
        // Adding some space between the text field and the button.
        const SizedBox(height: 10),
        // The 'Confirm' button.
        ElevatedButton(
          onPressed: () => {
            _onConfirm(),
            // Navigator.of(context).push(
            //   MaterialPageRoute(
            //     builder: (_) => RoomScreen(ID: playerID.toString()),
            //   ),
            // ),
          },
          child: const Text('Confirm'), // The text inside the button.
        ),
      ],
    );
  }
}
