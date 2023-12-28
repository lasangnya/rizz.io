// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/chatroom/powerupScreen.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/UI/widgets/counterSelect.dart'; // Importing the CounterSelect widget

/// RoomConfigurationScreen allows the user to configure the settings of a game room.
class RoomConfigurationScreen extends StatefulWidget {
  final String playerName; // Name of the player configuring the room
  final String avatarID; // Avatar ID for the player

  const RoomConfigurationScreen({
    Key? key,
    required this.playerName,
    required this.avatarID,
  }) : super(key: key);

  @override
  _RoomConfigurationScreenState createState() =>
      _RoomConfigurationScreenState();
}

class _RoomConfigurationScreenState extends State<RoomConfigurationScreen> {
  // Default selected values for room configuration
  String _selectedNumberOfPlayers = '4';
  String _selectedTimeLimit = '30 Seconds';
  String _selectedNumberOfRounds = '1';

  // Options available for each setting
  final List<String> _numberOfPlayersOptions = ['4', '5', '6', '7', '8'];
  final List<String> _timeLimitOptions = [
    '30 Seconds',
    '1 Minute',
    '2 Minutes'
  ];
  final List<String> _numberOfRoundsOptions = ['1', '2', '3', '4', '5'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Background decoration with a linear gradient
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFE5E5), Color(0xFFFFFFFF)],
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 60.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            // Widget to select the number of players
            CounterSelect(
              label: "Number of Players",
              options: _numberOfPlayersOptions,
              onSelected: (value) {
                setState(() {
                  _selectedNumberOfPlayers = value;
                });
              },
            ),
            const SizedBox(height: 50),
            // Widget to select the time limit for each round
            CounterSelect(
              label: "Time Limit",
              options: _timeLimitOptions,
              onSelected: (value) {
                setState(() {
                  _selectedTimeLimit = value;
                });
              },
            ),
            const SizedBox(height: 50),
            // Widget to select the number of rounds
            CounterSelect(
              label: "Number of Rounds",
              options: _numberOfRoundsOptions,
              onSelected: (value) {
                setState(() {
                  _selectedNumberOfRounds = value;
                });
              },
            ),
            const SizedBox(height: 40),
            // Button to confirm the room settings and navigate to the next screen
            buttonTemplate(
              text: 'Confirm',
              color: const Color(0xFFFFFFFF),
              textColor: const Color(0xFF445069),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PowerupScreen(
                      playerName: widget.playerName,
                      avatarID: widget.avatarID,
                      //forward the following to a necessary class
                      //numberOfPlayers: _selectedNumberOfPlayers,
                      //timeLimit: _selectedTimeLimit,
                      //numberOfRounds: _selectedNumberOfRounds,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
