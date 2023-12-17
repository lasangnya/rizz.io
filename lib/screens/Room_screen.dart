import 'dart:ffi';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:password_generator/src/password_generator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RoomScreen extends StatelessWidget {
  final String ID;


  const RoomScreen({
    required this.ID,
    Key? key,
  }) : super(key: key);

  Future<void> retrieveRoom() async {
    try {
      CollectionReference<Map<String, dynamic>> collectionRef =
      FirebaseFirestore.instance.collection('rooms');

      // Create a query to retrieve documents where the specified field matches the value
      QuerySnapshot<Map<String, dynamic>> querySnapshot =
      await collectionRef.where('id', isEqualTo: ID).get();

      // Check if any documents match the query
      if (querySnapshot.docs.isNotEmpty) {
        // Retrieve the first document from the result
        DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
            querySnapshot.docs.first;

        // Access the data from the document
        Map<String, dynamic>? data = documentSnapshot.data();
        print('Document retrieved: $data');
      } else {
        print('No documents found with the specified field value.');
      }
    } catch (e) {
      print('Error retrieving document: $e');
    }
  }






  void retrieveRooms(){
    final firestore = FirebaseFirestore.instance;
    final CollectionReference<Map<String, dynamic>> myRoom = firestore.collection('rooms');
    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: myRoom.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return CircularProgressIndicator();
        }

        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }

        // Extract data from the snapshot
        final List<DocumentSnapshot<Map<String, dynamic>>> documents =
            snapshot.data?.docs ?? [];

        // Use the documents to update your UI
        // For example, you might want to display them in a ListView
        return ListView.builder(
          itemCount: documents.length,
          itemBuilder: (context, index) {
            final data = documents[index].data();
            // Build UI elements using the data
            return ListTile(
              title: Text(data?['title'] ?? ''),
              subtitle: Text(data?['subtitle'] ?? ''),
            );
          },
        );
      },
    );
  }





  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;
    final CollectionReference<Map<String, dynamic>> myRoom = firestore.collection('rooms');
    retrieveRoom();
    return Scaffold(
      appBar: AppBar(title: Text(ID)),
      body:
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: myRoom.snapshots(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return CircularProgressIndicator();
      }

      if (snapshot.hasError) {
        return Text('Error: ${snapshot.error}');
      }

      // Extract data from the snapshot
      final List<DocumentSnapshot<Map<String, dynamic>>> documents =
          snapshot.data?.docs ?? [];

      // Use the documents to update your UI
      // For example, you might want to display them in a ListView
      return ListView.builder(
        itemCount: documents.length,
        itemBuilder: (context, index) {
          final data = documents[index].data();
          // Build UI elements using the data
          return SizedBox(
              child:
                Column(
                  children: [
                    Text('Room ID ${data?['id'].toString()}'),
                    Text('Player Count ${data?['players'].toString()}'),
                    Text('CountDown in seconds ${data?['countdown'].toString()}'),
                    Text('Round Count ${data?['rounds'].toString()}'),
                    Text('Round Count ${data?['timestamp'].toString()}'),
                  ],
                ),
          );
        },
      );
    }
        )
    );
  }


}