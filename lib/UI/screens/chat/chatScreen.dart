import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:rizz/UI/screens/chatroom/waitingRoomScreen.dart';
import 'package:rizz/UI/screens/leaderboard/leaderboardScreen.dart';
import 'package:rizz/UI/screens/start/startScreen.dart';
import 'package:rizz/UI/widgets/ActionButton.dart';
import 'package:rizz/UI/widgets/ChatBubble.dart';
import 'package:rizz/UI/widgets/profilePictureNameWidget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/db/chatManager.dart';
import 'package:rizz/db/checkSelections.dart';
import 'package:rizz/screens/timer.dart';

/// ChatScreen is a widget for displaying and managing chat interactions in the game.
/// Sender is the owner of device
/// sender is to the right side of the screen

class ChatScreen extends StatefulWidget {
  final String roomID; // Identifier for the chat room
  final String senderID; // Identifier for the sender
  final String receiverID; // Identifier for the receiver

  const ChatScreen({
    Key? key,
    required this.roomID,
    required this.senderID,
    required this.receiverID,
  }) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  ChatManager chatManager = ChatManager();
  Timer? _timer;

  late Future<DocumentSnapshot<Map<String, dynamic>>> _futureDocumentSnapshot;
  late String _documentID;
  late String _senderName;
  late String _receiverName;
  late Stream<int> _senderPointsStream;
  late Stream<int> _receiverPointsStream;
  late int roundNumber = 0;
  late int senderPowerupID = 0;
  late int receiverPowerupID = 0;
  int remainingTime = 30; // Initial countdown time in seconds

  DateTime? lastPressed;

  @override
  void initState() {
    super.initState();
    chatManager = ChatManager();
    //set sender and receiver ready state to false
    chatManager.setPlayerReadyState(
        roomID: widget.roomID, playerID: widget.senderID, ready: false);
    chatManager.setPlayerReadyState(
        roomID: widget.roomID, playerID: widget.receiverID, ready: false);
    // Get information about the chat room
    _futureDocumentSnapshot =
        getFutureDocumentSnapshotFromRef('rooms', 'id', widget.roomID);
    // Set up listeners to update chat room
    _futureDocumentSnapshot.then((value) {
      setState(() {
        DocumentSnapshot<Map<String, dynamic>> documentSnapshot = value;
        _documentID = documentSnapshot.id;
      });
    });

    //keep listening to the room commenced state
    /*roundCommencedListener(widget.roomID).listen((roundCommenced) {
      if (roundCommenced == false) {
        Navigator.pushReplacement(
          // Navigate to theleaderboard screen if roundCommenced is false
          context,
          MaterialPageRoute(
              builder: (context) => LeaderboardScreen(
                  roomID: widget.roomID, playerID: widget.senderID)),
        );
      }
    });*/

    // get realtime information for the player score floating widgets

    _senderPointsStream =
        getPlayerPointsStream('players', 'id', widget.senderID, 'points');
    _receiverPointsStream =
        getPlayerPointsStream('players', 'id', widget.receiverID, 'points');

    // Set up listeners to update sender and receiver
    getPlayerNameFromRef('players', 'id', widget.senderID, 'name')
        .then((value) {
      setState(() {
        _senderName = value;
      });
    });

    // Set up listeners to update receiver
    getPlayerNameFromRef('players', 'id', widget.receiverID, 'name')
        .then((value) {
      setState(() {
        _receiverName = value;
      });
    });

    //get the round number from the room
    getRoomData('rooms', 'id', widget.roomID, 'roundNumber')
        .then((fetchedRoundNumber) {
      setState(() {
        roundNumber = fetchedRoundNumber;
      });
    });

    //get the countdown counter from the room
    getRoomData('rooms', 'id', widget.roomID, 'countdown')
        .then((fetchedCountdown) {
      setState(() {
        remainingTime = fetchedCountdown;
      });
    });

    //fetch the powerupID of the sender
    getPowerupIDfromPlayer('players', 'id', widget.senderID, 'powerup')
        .then((fetchedPowerupID) {
      senderPowerupID = fetchedPowerupID;
    });

    //fetch the powerupID of the receiver
    getPowerupIDfromPlayer('players', 'id', widget.receiverID, 'powerup')
        .then((fetchedPowerupID) {
      receiverPowerupID = fetchedPowerupID;
    });

    //check for reckless lover powerup
    if (senderPowerupID == 2) {
      //checkAndHandleRecklessLover('player', 'id', widget.receiverID, 'points');
    }
  }

  /// Handles the action when the 'Heart' button is pressed
  void _handleHeart() {
    // Powerup conditions for receiver
    if (receiverPowerupID == 3) {
      modifyPlayerPointsFromRef('players', 'id', widget.senderID, 'points', 1);
      modifyPlayerPointsFromRef(
          'players', 'id', widget.receiverID, 'points', 2);
    } else if (receiverPowerupID == 4) {
      modifyPlayerPointsFromRef(
          'players', 'id', widget.receiverID, 'points', 1);
    }

    // Powerup conditions for sender
    if (senderPowerupID == 3) {
      modifyPlayerPointsFromRef('players', 'id', widget.senderID, 'points', 2);
      modifyPlayerPointsFromRef(
          'players', 'id', widget.receiverID, 'points', 1);
    } else if (senderPowerupID == 4) {
      modifyPlayerPointsFromRef('players', 'id', widget.senderID, 'points', 1);
    }

    // Common conditions for both sender and receiver
    if ((senderPowerupID != 3 || senderPowerupID != 4) &&
        (receiverPowerupID != 3 || receiverPowerupID != 4)) {
      modifyPlayerPointsFromRef('players', 'id', widget.senderID, 'points', 1);
      modifyPlayerPointsFromRef(
          'players', 'id', widget.receiverID, 'points', 1);
    }
    _scrollToBottom();
  }

  /// Handles the action when the 'Reject' button is pressed
  void _handleReject() {
    // Powerup conditions for receiver
    if (receiverPowerupID == 1) {
      modifyPlayerPointsFromRef('players', 'id', widget.senderID, 'points', -2);
    } else if (receiverPowerupID == 2) {
      modifyPlayerPointsFromRef('players', 'id', widget.senderID, 'points', -1);
      modifyPlayerPointsFromRef(
          'players', 'id', widget.receiverID, 'points', 1);
    }

    // Powerup conditions for sender
    if (senderPowerupID == 1) {
      modifyPlayerPointsFromRef(
          'players', 'id', widget.receiverID, 'points', -2);
    } else if (senderPowerupID == 2) {
      modifyPlayerPointsFromRef(
          'players', 'id', widget.receiverID, 'points', -1);
      modifyPlayerPointsFromRef('players', 'id', widget.senderID, 'points', 1);
    }
    //Increment reject points in the databse
    //handleRejectPoints('players', 'id', widget.receiverID, 'rejects');

    // // Navigate to the WaitingRoomScreen or LeaderboardScreen as needed
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LeaderboardScreen(
          roomID: widget.roomID,
          playerID: widget.senderID,
        ),
      ),
    );
  }

  /// Handles the action when the 'Send' button is pressed
  void _handleSend() async {
    final String messageText = _messageController.text;

    if (messageText.isNotEmpty) {
      // Add a new message to the chat
      sendMessage(_documentID, _senderName, _receiverName, widget.roomID,
          widget.senderID, widget.receiverID, messageText, 1);
      _messageController.clear(); // Clear the input field after sending

      _scrollToBottom(); // Automatically scroll to the newest message
    }
  }

  //to avoid memory leak
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    //willPopScope monitors the back button and restric the user from going back
    return WillPopScope(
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
          // Navigate back to the start screen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const startScreen()),
          );
          return false; // Allows the screen to be popped
        }
      },
      // Main UI layout of the ChatScreen
      child: Scaffold(
        body: FutureBuilder(
          // Use FutureBuilder to handle asynchronous data loading
          future: Future.wait([
            _futureDocumentSnapshot,
          ]),
          builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: buildLoadingIndicator());
            } else if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            } else {
              // The rest of your build method using extracted values
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFFFE5E5),
                      Color(0xFFFFFFFF),
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    // Profile pictures and round information at the top
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Receiver's profile picture and points
                        StreamBuilder<int>(
                          stream: _receiverPointsStream,
                          builder: (context, snapshot) {
                            return buildPointsContainer(
                                snapshot.data ?? 0, true);
                          },
                        ),
                        const SizedBox(
                          width: 30,
                        ),
                        Column(
                          children: [
                            Text(
                              "ROUND $roundNumber",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Color(0xFF445069),
                              ),
                            ),
                            CountdownTimer(
                              initialTime: remainingTime,
                              onTimerComplete: () {
                                // Handle timer completion
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => LeaderboardScreen(
                                            roomID: widget.roomID,
                                            playerID: widget.senderID,
                                          )),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(
                          width: 30,
                        ),
                        // Sender's profile picture and points
                        StreamBuilder<int>(
                          stream: _senderPointsStream,
                          builder: (context, snapshot) {
                            return buildPointsContainer(
                                snapshot.data ?? 0, false);
                          },
                        ),
                      ],
                    ),
                    // Chat messages displayed in a scrollable list
                    Expanded(
                        child:
                            _buildChatBubbleContent(_documentID, _senderName)),
                    // Heart and Reject action buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ActionButton(
                          heart: true,
                          onPressed: _handleHeart,
                        ),
                        const SizedBox(
                          width: 100,
                        ),
                        ActionButton(
                          heart: false,
                          onPressed: _handleReject,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Chat input field and send button
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: const Color(0xFFFFFFFF),
                              hintText: "Start typing",
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.send),
                          color: const Color(0xFF756AB6),
                          onPressed: _handleSend,
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }
          },
        ),
      ),
    );
  }

  //return floating button widget with profile pictures for sender and receiver
  Widget buildPointsContainer(int points, bool isReceiver) {
    return Stack(
      alignment: isReceiver ? Alignment.centerLeft : Alignment.centerRight,
      children: [
        profilePictureName(
          playerID: isReceiver ? widget.receiverID : widget.senderID,
        ),
        Positioned(
          left: isReceiver ? 0 : null,
          right: isReceiver ? null : 0,
          child: Container(
            width: 40, // Adjust the size as needed
            height: 40, // Adjust the size as needed
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$points',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Asynchronous method to build the content of the message list.
  Widget _buildChatBubbleContent(String documentID, String sender) {
    // Stream to get real-time messages
    return StreamBuilder<QuerySnapshot>(
      stream: getMessages(documentID, widget.senderID, widget.receiverID, 1),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text('Error: ${snapshot.error}');
        switch (snapshot.connectionState) {
          case ConnectionState.waiting:
            return Center(child: buildLoadingIndicator());
          default:
            return ListView(
              controller: _scrollController,
              children: snapshot.data!.docs.map((DocumentSnapshot document) {
                Map<String, dynamic> data =
                    document.data() as Map<String, dynamic>;
                // Check if the message is from the sender
                bool isSender = data['sender'] == sender;
                return ChatBubble(
                  message: data['message'],
                  isOut: isSender,
                  senderName: data['sender'],
                  time: data['time'].toString(),
                );
              }).toList(),
            );
        }
      },
    );
  }

  /// Scrolls to the bottom of the chat when a new message is sent or received
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent, // Scroll to the bottom
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  // Stream function to get messages from Firestore in real-time.
  Stream<QuerySnapshot> getMessages(
      String documentID, String senderId, String receiverId, int roundNumber) {
    // Create a common subcollection ID by combining sender and receiver IDs in ascending order
    String subcollectionId = senderId.compareTo(receiverId) < 0
        ? '${senderId}_$receiverId'
        : '${receiverId}_$senderId';

    return FirebaseFirestore.instance
        .collection('rooms')
        .doc(documentID)
        .collection('messages')
        .doc(subcollectionId) // Use the common subcollection ID
        .collection('messages') // Subcollection for messages
        .where('roundNumber', isEqualTo: roundNumber) // Filter by roundNumber
        .orderBy('time') // Ordering messages by timestamp.
        .snapshots(); // Real-time updates.
  }

// Function to send a message to Firestore.
  Future<void> sendMessage(
      String documentID,
      String sender,
      String receiver,
      String roomId,
      String senderId,
      String receiverId,
      String message,
      int roundNumber) async {
    // Create a common subcollection ID by combining sender and receiver IDs in ascending order
    String subcollectionId = senderId.compareTo(receiverId) < 0
        ? '${senderId}_$receiverId'
        : '${receiverId}_$senderId';

    await FirebaseFirestore.instance
        .collection('rooms')
        .doc(documentID)
        .collection('messages')
        .doc(subcollectionId) // Use the subcollection ID
        .collection('messages') // Create a subcollection for messages
        .add({
      'roomId': roomId, // Room ID.
      'sender': sender, // Sender ID or name.
      'receiver': receiver, // Receiver ID or name.
      'message': message, // Message text.
      'time': FieldValue.serverTimestamp(), // Timestamp of the message.
      'roundNumber': roundNumber, // Round number for the message.
    });
  }

  // Function to get a future document snapshot from Firestore.
  Future<DocumentSnapshot<Map<String, dynamic>>>
      getFutureDocumentSnapshotFromRef(
          String ref, String field, String value) async {
    CollectionReference<Map<String, dynamic>> collectionRef =
        FirebaseFirestore.instance.collection(ref);

    // Create a query to retrieve documents where the specified field matches the value
    QuerySnapshot<Map<String, dynamic>> querySnapshot =
        await collectionRef.where(field, isEqualTo: value).get();

    return querySnapshot.docs.first;
  }

// Function to get player name from Firestore.
  Future<String> getPlayerNameFromRef(
      String ref, String field, String value, String documentField) async {
    CollectionReference<Map<String, dynamic>> collectionRef =
        FirebaseFirestore.instance.collection(ref);

    // Create a query to retrieve documents where the specified field matches the value
    QuerySnapshot<Map<String, dynamic>> querySnapshot =
        await collectionRef.where(field, isEqualTo: value).get();

    // Retrieve the first document from the result
    DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
        querySnapshot.docs.first;

    // Access the "name" field from the document
    String documentValue = documentSnapshot.data()?[documentField] ?? '';

    return documentValue;
  }

  // Function to get player points from Firestore.
  Future<int> getPlayerPointsFromRef(
      String ref, String field, String value, String documentField) async {
    CollectionReference<Map<String, dynamic>> collectionRef =
        FirebaseFirestore.instance.collection(ref);

    // Create a query to retrieve documents where the specified field matches the value
    QuerySnapshot<Map<String, dynamic>> querySnapshot =
        await collectionRef.where(field, isEqualTo: value).get();

    // Retrieve the first document from the result
    DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
        querySnapshot.docs.first;

    // Access the "name" field from the document
    int documentValue = documentSnapshot.data()?[documentField];

    return documentValue;
  }

  // Function to increase player points from Firestore.
  Future<void> modifyPlayerPointsFromRef(String ref, String field, String value,
      String documentField, int increaseAmount) async {
    CollectionReference<Map<String, dynamic>> collectionRef =
        FirebaseFirestore.instance.collection(ref);

    // Create a query to retrieve documents where the specified field matches the value
    QuerySnapshot<Map<String, dynamic>> querySnapshot =
        await collectionRef.where(field, isEqualTo: value).get();

    // Check if any documents match the query
    if (querySnapshot.docs.isNotEmpty) {
      // Retrieve the first document from the result
      DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
          querySnapshot.docs.first;

      // Get the current points
      int currentPoints = documentSnapshot.data()?[documentField] ?? 0;

      // Update the points by incrementing it by 1
      int newPoints = currentPoints + increaseAmount;

      // Update the document directly
      await documentSnapshot.reference.update({
        documentField: newPoints,
      });
    } else {
      // Handle the case where no documents match the query
      print('No documents found for the specified query.');
    }
  }

  // Stream function to get player points from Firestore in real-time.
  Stream<int> getPlayerPointsStream(
      String ref, String field, String value, String documentField) {
    return FirebaseFirestore.instance
        .collection(ref)
        .where(field, isEqualTo: value)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.first.data()[documentField] ?? 0;
      }
      return 0;
    });
  }

  // Future function to retrieve the round number -- useful to implement powerups
  //also used to retrieve countdown
  Future<int> getRoomData(
      String ref, String field, String value, String documentField) async {
    var roomQuerySnapshot = await FirebaseFirestore.instance
        .collection(ref)
        .where(field, isEqualTo: value)
        .limit(1)
        .get();

    if (roomQuerySnapshot.docs.isNotEmpty) {
      return roomQuerySnapshot.docs.first.data()[documentField] ?? 0;
    } else {
      throw Exception('Room not found');
    }
  }

  Future<int> getPowerupIDfromPlayer(
      String ref, String field, String value, String documentField) async {
    var roomQuerySnapshot = await FirebaseFirestore.instance
        .collection(ref)
        .where(field, isEqualTo: value)
        .limit(1)
        .get();

    if (roomQuerySnapshot.docs.isNotEmpty) {
      return roomQuerySnapshot.docs.first.data()[documentField] ?? 0;
    } else {
      throw Exception('Player not found');
    }
  }

  void handleRejectPoints(
      String ref, String field, String value, String documentField) async {
    CollectionReference<Map<String, dynamic>> collectionRef =
        FirebaseFirestore.instance.collection(ref);
    QuerySnapshot<Map<String, dynamic>> querySnapshot =
        await collectionRef.where(field, isEqualTo: value).get();
    if (querySnapshot.docs.isNotEmpty) {
      DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
          querySnapshot.docs.first;
      int currentPoints = documentSnapshot.data()?[documentField] ?? 0;
      int newPoints = currentPoints + 1;
      await documentSnapshot.reference.update({
        documentField: newPoints,
      });
    } else {
      // Handle the case where no documents match the query
      print('No documents found for the specified query.');
    }
    //setRoundCommencedState(widget.roomID, false);
  }

//loading animation
  Widget buildLoadingIndicator() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LinearProgressIndicator(
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
          ),
          const SizedBox(height: 10),
          Text(
            "Loaiding...",
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////===powerup related
//check the requirements of Psychic powerup and update points
  void checkAndHandlePsychic(
      String ref, String field, String value, String documentField) async {
    //TODO// Check if the receiver is in sender's selected list.
    bool isSenderInROunds = await CheckSelections().isSenderInRounds(
        roomID: widget.roomID,
        selectionOwner: widget.senderID,
        checkID: widget.receiverID,
        rounds: [1]);
    //if so to the below
    if (isSenderInROunds) {
      CollectionReference<Map<String, dynamic>> collectionRef =
          FirebaseFirestore.instance.collection(ref);
      QuerySnapshot<Map<String, dynamic>> querySnapshot =
          await collectionRef.where(field, isEqualTo: value).get();
      if (querySnapshot.docs.isNotEmpty) {
        DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
            querySnapshot.docs.first;
        int currentPoints = documentSnapshot.data()?[documentField] ?? 0;
        int newPoints = currentPoints - 1;
        await documentSnapshot.reference.update({
          documentField: newPoints,
        });
      } else {
        // Handle the case where no documents match the query
        print('No documents found for the specified query.');
      }
    } else {
      print('Sender not eligible for points');
    }
  }

  //validate reckless lover and do the necessary
  void checkAndHandleRecklessLover(
      String ref, String field, String value, String documentField) async {
    //TODO// Check if sender and receiver in the second round
    //if so to the below
    bool isSenderInROunds = await CheckSelections().isSenderInRounds(
        roomID: widget.roomID,
        selectionOwner: widget.receiverID,
        checkID: widget.senderID,
        rounds: [1, 2]);

    if (isSenderInROunds) {
      increasePlayerPointsForRecklessLover(
          'players', 'id', widget.senderID, 'points'); //increase points

      //decrease points for receiver
      CollectionReference<Map<String, dynamic>> collectionRef =
          FirebaseFirestore.instance.collection(ref);
      QuerySnapshot<Map<String, dynamic>> querySnapshot =
          await collectionRef.where(field, isEqualTo: value).get();
      if (querySnapshot.docs.isNotEmpty) {
        DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
            querySnapshot.docs.first;
        int currentPoints = documentSnapshot.data()?[documentField] ?? 0;
        int newPoints = currentPoints - 2;
        await documentSnapshot.reference.update({
          documentField: newPoints,
        });
      } else {
        // Handle the case where no documents match the query
        print('No documents found for the specified query.');
      }
    } else {
      print('Sender not eligible for points');
    }
  }

  // Function to increase player points from Firestore.
  Future<void> increasePlayerPointsForRecklessLover(
      String ref, String field, String value, String documentField) async {
    CollectionReference<Map<String, dynamic>> collectionRef =
        FirebaseFirestore.instance.collection(ref);

    // Create a query to retrieve documents where the specified field matches the value
    QuerySnapshot<Map<String, dynamic>> querySnapshot =
        await collectionRef.where(field, isEqualTo: value).get();

    // Check if any documents match the query
    if (querySnapshot.docs.isNotEmpty) {
      // Retrieve the first document from the result
      DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
          querySnapshot.docs.first;

      // Get the current points
      int currentPoints = documentSnapshot.data()?[documentField] ?? 0;

      // Update the points by incrementing it by 1
      int newPoints = currentPoints + 2;

      // Update the document directly
      await documentSnapshot.reference.update({
        documentField: newPoints,
      });
    } else {
      // Handle the case where no documents match the query
      print('No documents found for the specified query.');
    }
  }

  ////////////////////////////////////////////////////////////===powerup related
  ///
  ///round commencement listeners
  /*Stream<bool> roundCommencedListener(String roomID) {
    return FirebaseFirestore.instance
        .collection('rooms')
        .where('id', isEqualTo: roomID)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.first.data()['roundCommenced'] ?? false;
      } else {
        return false;
      }
    });
  }

  // method to write commenced state
  void setRoundCommencedState(String roomID, bool state) async {
    // Perform a one-time query to get the document reference
    var querySnapshot = await FirebaseFirestore.instance
        .collection('rooms')
        .where('id', isEqualTo: roomID)
        .limit(1)
        .get();

    // Check if the document exists before trying to update
    if (querySnapshot.docs.isNotEmpty) {
      DocumentReference roomDocRef = querySnapshot.docs.first.reference;
      // Perform the update on the document
      roomDocRef.update({'roundCommenced': state}).then((_) {
        print('Round commenced state set to true');
      }).catchError((error) {
        print('Failed to set round commenced state: $error');
        // Handle the error
        SnackBar(
          content: Text('Failed to set round commenced state: $error'),
        );
      });
    } else {
      print('No such room found to set round commenced state');
      // Handle the situation

      const SnackBar(
        content: Text('No such room found to set round commenced state'),
      );
    }
  }*/
}
