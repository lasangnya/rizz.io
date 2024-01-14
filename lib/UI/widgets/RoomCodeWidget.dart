import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

/// RoomCodeWidget is used to display the room code and provide options to copy or share it.
class RoomCodeWidget extends StatelessWidget {
  // roomCode is the unique identifier for the room.
  final String roomID;

  const RoomCodeWidget({
    Key? key,
    required this.roomID,
  }) : super(key: key);

  /// Copies the room code to the clipboard and shows a confirmation snackbar.
  void _copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: roomID));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Room code copied to clipboard!')),
    );
  }

  /// Shares the room code using the device's share sheet.
  void _shareRoomCode() {
    Share.share('Join my room in Rizz.io with this code: $roomID');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF756AB6),
        borderRadius: BorderRadius.circular(40),
      ),
      // Row widget to layout the room code and action buttons horizontally.
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SelectableText(
                    'Room Code: ',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.normal,
                      fontSize: 10,
                    ),
                  ),
                  SelectableText(
                    roomID, // Displays the actual room code
                    style: const TextStyle(
                      color: Color(0xFFE0AED0),
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
            const VerticalDivider(color: Colors.white54),
            // IconButton for copying the room code
            SizedBox(
              height: 50,
              width: 50,
              child: IconButton(
                icon: Image.asset('lib/assets/images/copy.png'),
                onPressed: () => _copyToClipboard(context),
              ),
            ),
            const VerticalDivider(color: Colors.white54),
            // IconButton for sharing the room code
            SizedBox(
              height: 50,
              width: 50,
              child: IconButton(
                icon: Image.asset('lib/assets/images/share.png'),
                onPressed: _shareRoomCode,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
