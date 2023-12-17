import 'dart:ffi';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:password_generator/src/password_generator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/screens/Room_screen.dart';


class RoomInputWidget extends StatefulWidget {
  const RoomInputWidget({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _RoomInputWidgetState createState() => _RoomInputWidgetState();
}

class _RoomInputWidgetState extends State<RoomInputWidget> {


  final List<int> players = <int>[3, 4, 5, 6, 7, 8];
  final List<int> countDown = <int>[30, 45, 60, 90, 120];
  final List<int> rounds = <int>[3, 4, 5];
  final _passwordGenerator = PasswordGenerator(
    length: 4,
    hasCapitalLetters: true,
    hasNumbers: true,
    hasSmallLetters: false,
    hasSymbols: false,
  );

  int? countDownValue;
  String? roomID;
  int? playersValue;
  int? roundsValue;

  _RoomInputWidgetState() {
    countDownValue = countDown[1];
    roomID = _passwordGenerator.generatePassword();
    playersValue = players[3];
    roundsValue = rounds.first;
  }


  final TextEditingController _nameController = TextEditingController();
  // A TextEditingController to keep track of the text in the text field.
  // Overriding the dispose method to clean up the controller when the widget is removed
  // from the widget tree to prevent memory leak.
  @override
  void refresh() {
    //doesnt work correctly
    _nameController.dispose();
    super.dispose();
    roomID = _passwordGenerator.generatePassword();
  }

  // Function that will be called when the 'Confirm' button is pressed.
  void _onConfirm() async {
    final enteredName =
    _nameController.text.trim(); // Retrieving and trimming the text

      // Reference to Firestore
      final firestore = FirebaseFirestore.instance;
      try {
        // Adding the room to a collection in Firestore
        await firestore.collection('rooms').add({
          'countdown': countDownValue,
          'id': roomID,
          'players': playersValue,
          'rounds': roundsValue,
          'timestamp' : FieldValue.serverTimestamp(),
        });
        // Optional: Show a success message or perform other actions upon successful write
        if (kDebugMode) {
          print('room added to Firestore: $roomID , with $playersValue players, $countDownValue second count down and $roundsValue rounds at ${FieldValue.serverTimestamp()}');
        }
        //refresh(); doesnt work correctly
      } catch (e) {
        // Handle any errors here
        if (kDebugMode) {
          print('Error adding room to Firestore: $e');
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
        SizedBox(
          width: 240,
          child: DropdownButtonFormField<int>(
            decoration: InputDecoration(
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(width: 3, color: Colors.deepPurpleAccent)
              )
            ),
              value:playersValue,
              items: players
                  .map((item) => DropdownMenuItem<int>(
                        value: item,
                        child: Text(item.toString()),
                      ))
                  .toList(),
              onChanged: (item) => setState(() => playersValue = item),
          ),
        ),
        SizedBox(
          width: 240,
          child: DropdownButtonFormField<int>(
            decoration: InputDecoration(
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(width: 3, color: Colors.deepPurpleAccent)
                )
            ),
            value:countDownValue,
            items: countDown
                .map((item) => DropdownMenuItem<int>(
              value: item,
              child: Text(item.toString()),
            ))
                .toList(),
            onChanged: (item) => setState(() => countDownValue = item),
          ),
        ),
        SizedBox(
          width: 240,
          child: DropdownButtonFormField<int>(
            decoration: InputDecoration(
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(width: 3, color: Colors.deepPurpleAccent)
                )
            ),
            value:roundsValue,
            items: rounds
                .map((item) => DropdownMenuItem<int>(
              value: item,
              child: Text(item.toString()),
            ))
                .toList(),
            onChanged: (item) => setState(() => roundsValue = item),
          ),
        ),
        // Adding some space between the text field and the button.
        const SizedBox(height: 10),
        // The 'Confirm' button.
        ElevatedButton(
          onPressed: () => {
            _onConfirm(),
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => RoomScreen(ID: roomID.toString()),
              ),
            ),
          },
          child: const Text('Confirm'), // The text inside the button.
        ),
      ],
    );
  }
}
