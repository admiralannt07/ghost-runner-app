class Lap {
  final int lapNumber;
  final Duration lapTime;
  final Duration splitTime;

  Lap({
    required this.lapNumber,
    required this.lapTime,
    required this.splitTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'lapNumber': lapNumber,
      'lapTimeMs': lapTime.inMilliseconds,
      'splitTimeMs': splitTime.inMilliseconds,
    };
  }

  factory Lap.fromMap(Map<String, dynamic> map) {
    return Lap(
      lapNumber: map['lapNumber'] as int,
      lapTime: Duration(milliseconds: map['lapTimeMs'] as int),
      splitTime: Duration(milliseconds: map['splitTimeMs'] as int),
    );
  }
}
