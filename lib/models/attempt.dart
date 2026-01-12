import 'lap.dart';

class Attempt {
  final String id;
  final String topicId;
  final Duration finalTime;
  final DateTime timestamp;
  final bool beatRecord;
  final List<Lap> laps;
  
  /// What was the target record when this attempt happened
  final Duration? targetAtTime;
  
  /// How much faster/slower than target (positive = ahead, negative = behind)
  final Duration? improvement;

  Attempt({
    required this.id,
    required this.topicId,
    required this.finalTime,
    required this.timestamp,
    required this.beatRecord,
    List<Lap>? laps,
    this.targetAtTime,
    this.improvement,
  }) : laps = laps ?? [];

  /// Create with automatic improvement calculation
  factory Attempt.create({
    required String id,
    required String topicId,
    required Duration finalTime,
    required DateTime timestamp,
    required Duration targetRecord,
    List<Lap>? laps,
  }) {
    final beatRecord = finalTime < targetRecord;
    final improvement = targetRecord - finalTime;
    
    return Attempt(
      id: id,
      topicId: topicId,
      finalTime: finalTime,
      timestamp: timestamp,
      beatRecord: beatRecord,
      laps: laps,
      targetAtTime: targetRecord,
      improvement: improvement,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'topicId': topicId,
      'finalTimeMs': finalTime.inMilliseconds,
      'timestamp': timestamp.toIso8601String(),
      'beatRecord': beatRecord,
      'laps': laps.map((lap) => lap.toMap()).toList(),
      'targetAtTimeMs': targetAtTime?.inMilliseconds,
      'improvementMs': improvement?.inMilliseconds,
    };
  }

  factory Attempt.fromMap(Map<String, dynamic> map) {
    // Convert nested laps list - Hive returns LinkedHashMap<dynamic, dynamic>
    final lapsList = map['laps'] as List?;
    final parsedLaps = lapsList?.map((lapData) {
      // Convert dynamic map to typed map for each lap
      final typedLapMap = Map<String, dynamic>.from(lapData as Map);
      return Lap.fromMap(typedLapMap);
    }).toList() ?? [];

    return Attempt(
      id: map['id'] as String,
      topicId: map['topicId'] as String,
      finalTime: Duration(milliseconds: map['finalTimeMs'] as int),
      timestamp: DateTime.parse(map['timestamp'] as String),
      beatRecord: map['beatRecord'] as bool,
      laps: parsedLaps,
      targetAtTime: map['targetAtTimeMs'] != null
          ? Duration(milliseconds: map['targetAtTimeMs'] as int)
          : null,
      improvement: map['improvementMs'] != null
          ? Duration(milliseconds: map['improvementMs'] as int)
          : null,
    );
  }
}
