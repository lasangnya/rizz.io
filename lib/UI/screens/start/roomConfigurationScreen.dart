// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/chatroom/powerupScreen.dart';
import 'package:rizz/UI/screens/start/lobbyScreen.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/UI/widgets/buttonTemplate.dart';
import 'package:rizz/UI/widgets/counterSelect.dart';
import 'package:rizz/db/addPlayertoRoom.dart';
import 'package:rizz/db/roomCreate.dart'; // Importing the CounterSelect widget

/// RoomConfigurationScreen allows the user to configure the settings of a game room.
class RoomConfigurationScreen extends StatefulWidget {
  final String playerID; // Name of the player configuring the room

  const RoomConfigurationScreen({
    Key? key,
    required this.playerID,
  }) : super(key: key);

  @override
  _RoomConfigurationScreenState createState() =>
      _RoomConfigurationScreenState();
}

class _RoomConfigurationScreenState extends State<RoomConfigurationScreen> {
  // Default selected values for room configuration
  String selectedNumberOfPlayers = '4';
  String selectedTimeLimit = '30 Seconds';
  String selectedNumberOfRounds = '1';

  DateTime? lastPressed;

  final AddPlayertoRoom _addPlayertoRoom =
      AddPlayertoRoom(); // Instantiate AddPlayertoRoom

  // Options available for each setting
  final List<String> _numberOfPlayersOptions = ['4', '5', '6', '7', '8'];
  final List<String> _timeLimitOptions = [
    '30 Seconds',
    '60 Seconds',
    '90 Seconds',
    '120 Seconds',
  ];
  final List<String> _numberOfRoundsOptions = ['1', '2', '3', '4', '5'];

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      //WillPopScope monitors the back button.
      onWillPop: () async {
        final now = DateTime.now();
        const maxDuration = Duration(seconds: 2);
        final isWarning =
            lastPressed == null || now.difference(lastPressed!) > maxDuration;

        if (isWarning) {
          lastPressed = DateTime.now();

          const snackBar = SnackBar(
            content: Text('Press back again to exit the game'),
            duration: maxDuration,
          );

          ScaffoldMessenger.of(context)
            ..removeCurrentSnackBar()
            ..showSnackBar(snackBar);

          return false; // Prevents the screen from being popped
        } else {
          // navigate back to the start screen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const startScreen(),
            ),
          );
          return false; // Allows the screen to be popped
        }
      },
      child: Scaffold(
        body: Container(
          // Background decoration with a linear gradient
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFE5E5), Color(0xFFFFFFFF)],
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 20.0),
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
                    selectedNumberOfPlayers = value;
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
                    selectedTimeLimit = value;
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
                    selectedNumberOfRounds = value;
                  });
                },
              ),
              const SizedBox(height: 40),
              // Button to confirm the room settings and navigate to the next screen
              buttonTemplate(
                text: 'Confirm',
                color: const Color(0xFFFFFFFF),
                textColor: const Color(0xFF445069),
                onPressed: () async {
                  int numberOfPlayers = int.parse(selectedNumberOfPlayers);
                  int numberOfRounds = int.parse(selectedNumberOfRounds);
                  String roomID = await RoomCreate.createNewRoom(
                      selectedNumberOfPlayers: numberOfPlayers,
                      selectedTimeLimit: selectedTimeLimit,
                      selectedNumberOfRounds: numberOfRounds);
                  //add current player to the 'players' sub collection in 'rooms' collection
                  //if only room creation is successfull.
                  bool playerAdded = await _addPlayertoRoom.addPlayerToRoom(
                    roomID: roomID,
                    playerID: widget.playerID,
                  );
                  if (playerAdded) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LobbyScreen(
                          playerID: widget.playerID,
                          roomID: roomID,
                          //forward the following to a necessary class
                          //numberOfPlayers: _selectedNumberOfPlayers,
                          //timeLimit: _selectedTimeLimit,
                          //numberOfRounds: _selectedNumberOfRounds,
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                            Text('Room creation failed. Please try again.'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
