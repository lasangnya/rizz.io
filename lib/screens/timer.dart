// I created a seperate class named chatbox in the folder db. Add this to where you see fit.
//Also I was planning to save messages related to each room to as a seperate collection.
//so messages can be retrieved faster
//or may be we can save it in rounds. I was thinking like this.
//But it can be different. Anyways we have to find a way to retieve messages faster.

//every message should contain
//room ID
//sender
//receiver
//message
//time
//round number

import 'package:flutter/material.dart';
import 'package:circular_countdown_timer/circular_countdown_timer.dart';

class timer extends StatefulWidget {
  final int duration;

  const timer({
    Key? key,
    required this.duration,
  }) : super(key: key);

  @override
  _timerState createState() => _timerState();
}

class _timerState extends State<timer> {
  final CountDownController _controller = CountDownController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('timer'),
      ),
      body: Center(
        child: CircularCountDownTimer(
          duration: widget.duration, // Accessing the duration using widget.
          initialDuration: 0,
          controller: _controller,
          width: 75,
          height: 75,
          ringColor: Colors.grey[300]!,
          fillColor: Colors.purpleAccent[100]!,
          backgroundColor: Colors.purple[500],
          strokeWidth: 20.0,
          strokeCap: StrokeCap.round,
          textStyle: const TextStyle(
            fontSize: 33.0,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          textFormat: CountdownTextFormat.S,
          isReverse: true,
          isReverseAnimation: true,
          isTimerTextShown: true,
          autoStart: true,
          onStart: () {
            debugPrint('Countdown Started');
          },
          onComplete: () {
            debugPrint('Countdown Ended');
          },
          onChange: (String timeStamp) {
            debugPrint('Countdown Changed $timeStamp');
          },
        ),
      ),
    );
  }
}
