class room {
  String id;
  int players;
  int countdown;
  int rounds;

  room({
    required this.id,
    this.players = 3,
    this.countdown = 60,
    this.rounds = 3,
  });

}