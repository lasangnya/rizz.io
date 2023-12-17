import 'dart:math';

class Player {
  String id;
  String name;
  int faceEmoji;
  int shadeColor;
  int accessory;

  Player({
    required this.id,
    String? name,
    this.faceEmoji = 0,
    this.shadeColor = 0,
    this.accessory = 0,
  }):  name = name ?? randomName();

  static String randomName() {
    return 'Guest${randomNumber(1000, 9999)}';
  }

  static int randomNumber(int min, int max) {
    final random = Random();
    return min + random.nextInt(max - min);
  }
}