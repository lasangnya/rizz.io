import 'dart:ffi';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:password_generator/src/password_generator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizz/screens/Room_screen.dart';
import 'package:share_plus/share_plus.dart';


class FileSharing extends StatelessWidget {
  final String ID;

  const FileSharing({
    required this.ID,
    Key? key,
  }) : super(key: key);

  shareButton(String title, Function()? onPressed){
    return Container(
      width: double.infinity,
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: ElevatedButton(
        style: ButtonStyle(
          backgroundColor: MaterialStateProperty.all(Colors.deepPurpleAccent),
        ),
        onPressed: onPressed,
        child: Text(
          title,
          style: const TextStyle(
              fontSize: 18
          ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    String ShareText = "Come play Rizz.io with me, Join Room: $ID";
    return Scaffold(
        appBar: AppBar(
          title: Text("File Sharing: $ID"),
        ),
        body:  SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              shareButton("Share Text & Link", () {
                Share.share(ShareText);
              }),
            ],
          ),
        )
    );
  }
}