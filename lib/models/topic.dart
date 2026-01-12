class Topic {
  final String id;
  final String name;
  final Duration targetRecord;
  final Duration? currentBest;
  final DateTime createdAt;
  final List<String> attemptIds;

  Topic({
    required this.id,
    required this.name,
    required this.targetRecord,
    this.currentBest,
    required this.createdAt,
    List<String>? attemptIds,
  }) : attemptIds = attemptIds ?? [];

  Topic copyWith({
    String? id,
    String? name,
    Duration? targetRecord,
    Duration? currentBest,
    DateTime? createdAt,
    List<String>? attemptIds,
  }) {
    return Topic(
      id: id ?? this.id,
      name: name ?? this.name,
      targetRecord: targetRecord ?? this.targetRecord,
      currentBest: currentBest ?? this.currentBest,
      createdAt: createdAt ?? this.createdAt,
      attemptIds: attemptIds ?? this.attemptIds,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'targetRecordMs': targetRecord.inMilliseconds,
      'currentBestMs': currentBest?.inMilliseconds,
      'createdAt': createdAt.toIso8601String(),
      'attemptIds': attemptIds,
    };
  }

  factory Topic.fromMap(Map<String, dynamic> map) {
    return Topic(
      id: map['id'] as String,
      name: map['name'] as String,
      targetRecord: Duration(milliseconds: map['targetRecordMs'] as int),
      currentBest: map['currentBestMs'] != null
          ? Duration(milliseconds: map['currentBestMs'] as int)
          : null,
      createdAt: DateTime.parse(map['createdAt'] as String),
      attemptIds: List<String>.from(map['attemptIds'] as List),
    );
  }
}
