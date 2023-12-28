// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/chatRoomScreen.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';

class RoomConfigurationScreen extends StatefulWidget {
  final String playerName;

  const RoomConfigurationScreen({
    Key? key,
    required this.playerName,
  }) : super(key: key);

  @override
  _RoomConfigurationScreenState createState() =>
      _RoomConfigurationScreenState();
}

class _RoomConfigurationScreenState extends State<RoomConfigurationScreen> {
  final List<String> _numberOfPlayers = ['4', '5', '6', '7', '8'];
  final List<String> _timeLimits = ['30 Seconds', '1 Minute', '2 Minutes'];
  final List<String> _numberOfRounds = ['1', '2', '3', '4', '5'];

  String? _selectedNumberOfPlayers;
  String? _selectedTimeLimit;
  String? _selectedNumberOfRounds;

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
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 60.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            const Text(
              "Number of Players",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF445069),
                fontWeight: FontWeight.bold,
                fontSize: 16.0,
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            DropdownButtonFormField<String>(
              value: _selectedNumberOfPlayers,
              decoration: InputDecoration(
                labelText: 'Number of Players',
                filled: true,
                fillColor: const Color(0xFFFFFFFF),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
              items: _numberOfPlayers.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  _selectedNumberOfPlayers = newValue;
                });
              },
            ),
            const SizedBox(height: 40), //between drop down and next text
            const Text(
              "Time Limit",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF445069),
                fontWeight: FontWeight.bold,
                fontSize: 16.0,
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            DropdownButtonFormField<String>(
              value: _selectedTimeLimit,
              decoration: InputDecoration(
                labelText: 'Time Limit',
                filled: true,
                fillColor: const Color(0xFFFFFFFF),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
              items: _timeLimits.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  _selectedTimeLimit = newValue;
                });
              },
            ),
            const SizedBox(height: 40), //between drop down and next text
            const Text(
              "Number of Rounds",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF445069),
                fontWeight: FontWeight.bold,
                fontSize: 16.0,
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            DropdownButtonFormField<String>(
              value: _selectedNumberOfRounds,
              decoration: InputDecoration(
                labelText: 'Number of Rounds',
                filled: true,
                fillColor: const Color(0xFFFFFFFF),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
              items: _numberOfRounds.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  _selectedNumberOfRounds = newValue;
                });
              },
            ),
            const SizedBox(height: 60), // Spacing before the confirm button
            buttonTemplate(
              text: 'Confirm',
              color: const Color(0xFFFFFFFF),
              textColor: const Color(0xFF445069),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          ChatRoomScreen(playerName: widget.playerName)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
