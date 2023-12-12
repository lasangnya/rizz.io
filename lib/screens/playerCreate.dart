import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

class NameInputWidget extends StatefulWidget {
  const NameInputWidget({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _NameInputWidgetState createState() => _NameInputWidgetState();
}

class _NameInputWidgetState extends State<NameInputWidget> {
  final TextEditingController _nameController =
      TextEditingController(); // A TextEditingController to keep track of the text in the text field.

  // Overriding the dispose method to clean up the controller when the widget is removed
  // from the widget tree to prevent memory leak.
  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // Function that will be called when the 'Confirm' button is pressed.
  void _onConfirm() async {
    final enteredName =
        _nameController.text.trim(); // Retrieving and trimming the text

    if (enteredName.isNotEmpty) {
      // Reference to Firestore
      final firestore = FirebaseFirestore.instance;

      try {
        // Adding the name to a collection in Firestore
        await firestore.collection('names').add({
          'name': enteredName, // Storing the entered name
          'timestamp':
              FieldValue.serverTimestamp(), // Optional: adding a timestamp
        });

        // Optional: Show a success message or perform other actions upon successful write
        if (kDebugMode) {
          print('Name added to Firestore: $enteredName');
        }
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
          onPressed:
              _onConfirm, // Specifying the function to call when the button is pressed.
          child: const Text('Confirm'), // The text inside the button.
        ),
      ],
    );
  }
}
