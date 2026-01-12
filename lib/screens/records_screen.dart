import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/topic.dart';
import '../providers/topic_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/attempt_card.dart';

class RecordsScreen extends ConsumerWidget {
  final Topic topic;

  const RecordsScreen({
    super.key,
    required this.topic,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attempts = ref.read(topicProvider.notifier).getAttemptsForTopic(topic.id);
    
    // Calculate stats
    final totalAttempts = attempts.length;
    final recordsBroken = attempts.where((a) => a.beatRecord).length;
    final bestTime = attempts.isNotEmpty
        ? attempts.map((a) => a.finalTime).reduce((a, b) => a < b ? a : b)
        : null;
    final avgTime = attempts.isNotEmpty
        ? Duration(
            milliseconds: (attempts.map((a) => a.finalTime.inMilliseconds).reduce((a, b) => a + b) / 
                          attempts.length).round())
        : null;

    return Scaffold(
      backgroundColor: AppColors.baseBackground,
      appBar: AppBar(
        backgroundColor: AppColors.baseBackground,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            const Text('Records'),
            Text(
              topic.name,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: attempts.isEmpty
          ? _buildEmptyState()
          : CustomScrollView(
              slivers: [
                // Stats summary
                SliverToBoxAdapter(
                  child: _buildStatsCard(
                    totalAttempts: totalAttempts,
                    recordsBroken: recordsBroken,
                    bestTime: bestTime,
                    avgTime: avgTime,
                  ),
                ),
                
                // Section header
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
                    child: Text(
                      'Attempt History',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                
                // Attempts list
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return AttemptCard(attempt: attempts[index]);
                      },
                      childCount: attempts.length,
                    ),
                  ),
                ),
                
                // Bottom padding
                const SliverToBoxAdapter(
                  child: SizedBox(height: 32),
                ),
              ],
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.elevatedSurface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.history,
              size: 40,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No attempts yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Complete your first run to see history',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard({
    required int totalAttempts,
    required int recordsBroken,
    Duration? bestTime,
    Duration? avgTime,
  }) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Statistics',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatItem(
                label: 'Total Attempts',
                value: totalAttempts.toString(),
                icon: Icons.timer_outlined,
              ),
              const SizedBox(width: 16),
              _buildStatItem(
                label: 'Records Beaten',
                value: recordsBroken.toString(),
                icon: Icons.emoji_events,
                valueColor: recordsBroken > 0 ? AppColors.recordBeaten : null,
              ),
            ],
          ),
          if (bestTime != null || avgTime != null) ...[
            const SizedBox(height: 16),
            const Divider(color: AppColors.border),
            const SizedBox(height: 16),
            Row(
              children: [
                if (bestTime != null)
                  _buildStatItem(
                    label: 'Best Time',
                    value: _formatDuration(bestTime),
                    icon: Icons.star,
                    valueColor: AppColors.personalBest,
                  ),
                if (bestTime != null && avgTime != null)
                  const SizedBox(width: 16),
                if (avgTime != null)
                  _buildStatItem(
                    label: 'Average Time',
                    value: _formatDuration(avgTime),
                    icon: Icons.show_chart,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required IconData icon,
    Color? valueColor,
  }) {
    return Expanded(
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.interactiveSurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 18,
              color: valueColor ?? AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'monospace',
                    color: valueColor ?? AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    final milliseconds =
        (duration.inMilliseconds % 1000).toString().padLeft(3, '0');
    return '$minutes:$seconds:$milliseconds';
  }
}
