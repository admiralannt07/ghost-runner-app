import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/topic.dart';
import '../models/attempt.dart';

class TopicNotifier extends Notifier<List<Topic>> {
  late Box<dynamic> _topicBox;
  late Box<dynamic> _attemptBox;

  @override
  List<Topic> build() {
    _topicBox = Hive.box('topics');
    _attemptBox = Hive.box('attempts');
    return _loadTopics();
  }

  List<Topic> _loadTopics() {
    return _topicBox.values
        .map((data) => Topic.fromMap(Map<String, dynamic>.from(data as Map)))
        .toList();
  }

  Future<void> addTopic(Topic topic) async {
    await _topicBox.put(topic.id, topic.toMap());
    state = [...state, topic];
  }

  Future<void> updateTopic(Topic topic) async {
    await _topicBox.put(topic.id, topic.toMap());
    state = [
      for (final t in state)
        if (t.id == topic.id) topic else t,
    ];
  }

  Future<void> deleteTopic(String topicId) async {
    await _topicBox.delete(topicId);
    state = state.where((t) => t.id != topicId).toList();

    // Also delete associated attempts
    final attemptsToDelete = _attemptBox.values
        .where((data) {
          final attempt =
              Attempt.fromMap(Map<String, dynamic>.from(data as Map));
          return attempt.topicId == topicId;
        })
        .map((data) =>
            Attempt.fromMap(Map<String, dynamic>.from(data as Map)).id)
        .toList();

    for (final attemptId in attemptsToDelete) {
      await _attemptBox.delete(attemptId);
    }
  }

  Future<void> addAttempt(Attempt attempt) async {
    await _attemptBox.put(attempt.id, attempt.toMap());

    // Update topic's current best if this attempt beat the record
    final topicIndex = state.indexWhere((t) => t.id == attempt.topicId);
    if (topicIndex == -1) return;

    final topic = state[topicIndex];
    if (attempt.beatRecord) {
      final updatedTopic = topic.copyWith(
        currentBest: attempt.finalTime,
        attemptIds: [...topic.attemptIds, attempt.id],
      );
      await updateTopic(updatedTopic);
    } else {
      final updatedTopic = topic.copyWith(
        attemptIds: [...topic.attemptIds, attempt.id],
      );
      await updateTopic(updatedTopic);
    }
  }

  List<Attempt> getAttemptsForTopic(String topicId) {
    return _attemptBox.values
        .map((data) => Attempt.fromMap(Map<String, dynamic>.from(data as Map)))
        .where((attempt) => attempt.topicId == topicId)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp)); // Most recent first
  }
}

// Providers using modern Riverpod 3.x API
final topicProvider = NotifierProvider<TopicNotifier, List<Topic>>(() {
  return TopicNotifier();
});

// Current selected topic - using Notifier instead of deprecated StateProvider
class SelectedTopicIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) {
    state = id;
  }
}

final selectedTopicIdProvider = NotifierProvider<SelectedTopicIdNotifier, String?>(() {
  return SelectedTopicIdNotifier();
});

final selectedTopicProvider = Provider<Topic?>((ref) {
  final selectedId = ref.watch(selectedTopicIdProvider);
  if (selectedId == null) return null;

  final topics = ref.watch(topicProvider);
  try {
    return topics.firstWhere((t) => t.id == selectedId);
  } catch (e) {
    return null;
  }
});
