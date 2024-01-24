class Powerup {
  int powerupID;
  late String title;
  late String description;

  Powerup(this.powerupID) {
    _initPowerup();
  }

  void _initPowerup() {
    switch (powerupID) {
      case 1:
        title = "The Psychic";
        description =
            "The Psychic starts the game with a bonus heart. If the Psychic asks someone out and gets rejected, that player loses a heart.";
        break;

      case 2:
        title = "The Reckless Lover";
        description =
            "The Reckless Lover steals two hearts from players they date the second night they date.";
        break;

      default:
        title = "N/A";
        description = "N/A";
    }
  }

  String getTitle() {
    return title;
  }

  String getDescription() {
    return description;
  }
}
