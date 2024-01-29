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
            "The Reckless Lover steals a hearts from players they date whenever they get rejected from a date.";
        break;

      case 3:
        title = "The Heartwrencher";
        description =
            "The Heartwrencher gains an extra heart whenever they successfully date someone.";
        break;

      case 4:
        title = "The Solitary Charmer";
        description =
            "The Solitary Charmer starts the game with a bonus heart. The Solitary Charmer selfishly claims the heart exclusively for themselves when they successfully date someone.";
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
