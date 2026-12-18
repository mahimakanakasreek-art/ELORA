import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/habit_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/garden_provider.dart';
import '../../providers/gamification_provider.dart';
import '../../services/export_service.dart';
import '../../core/constants/app_constants.dart';

class MonthlyRecapScreen extends StatefulWidget {
  const MonthlyRecapScreen({super.key});

  @override
  State<MonthlyRecapScreen> createState() => _MonthlyRecapScreenState();
}

class _MonthlyRecapScreenState extends State<MonthlyRecapScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month, 1);
  final GlobalKey _recapCardKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final habitProv = context.watch<HabitProvider>();
    final challengeProv = context.watch<ChallengeProvider>();
    final userProv = context.watch<UserProvider>();
    final gardenProv = context.watch<GardenProvider>();
    final gamProv = context.watch<GamificationProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    final stats = _computeStats(habitProv, challengeProv);
    final monthLabel = DateFormat('MMMM yyyy').format(_month);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Recap'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Share Recap Card',
            onPressed: () => _shareCard(monthLabel),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Month switcher
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () => setState(() {
                  _month = DateTime(_month.year, _month.month - 1, 1);
                }),
              ),
              Text(monthLabel,
                  style: Theme.of(context).textTheme.headlineSmall),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () => setState(() {
                  _month = DateTime(_month.year, _month.month + 1, 1);
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Shareable Recap Card
          RepaintBoundary(
            key: _recapCardKey,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.primary,
                    colorScheme.primary.withOpacity(0.82),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ELORA RECAP',
                            style: GoogleFonts.raleway(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            monthLabel,
                            style: GoogleFonts.raleway(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          AppConstants.logoPath,
                          width: 42,
                          height: 42,
                          errorBuilder: (_, __, ___) => const Text('🌿',
                              style: TextStyle(fontSize: 28)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _RecapMetric(
                        value: '${stats.habitsCompleted}',
                        label: 'Habits Done',
                      ),
                      _RecapMetric(
                        value: '${(stats.completionPct * 100).round()}%',
                        label: 'Consistency',
                      ),
                      _RecapMetric(
                        value: '${habitProv.longestEverStreak}d',
                        label: 'Best Streak',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _RecapMetric(
                        value: '${challengeProv.completedChallenges.length}',
                        label: 'Challenges',
                      ),
                      _RecapMetric(
                        value: '${gardenProv.totalGrowthProgress}%',
                        label: 'Garden Growth',
                      ),
                      _RecapMetric(
                        value: '${gamProv.unlockedCount}',
                        label: 'Collectibles',
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${userProv.displayName} • ${userProv.rankName}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13),
                        ),
                        Text(
                          '${userProv.xp} XP',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      AppConstants.appTagline,
                      style: GoogleFonts.lato(
                        color: Colors.white70,
                        fontSize: 10,
                        letterSpacing: 2.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () => _shareCard(monthLabel),
            icon: const Icon(Icons.share_rounded),
            label: const Text('Save & Share to WhatsApp / Social'),
          ),
        ],
      ),
    );
  }

  _MonthlyStats _computeStats(
      HabitProvider habitProv, ChallengeProvider challengeProv) {
    final start = DateTime(_month.year, _month.month, 1);
    final end = DateTime(_month.year, _month.month + 1, 0);
    int habitsCompleted = 0;
    int scheduledSlots = 0;

    DateTime d = start;
    while (!d.isAfter(end)) {
      final scheduled = habitProv.getHabitsForDate(d);
      scheduledSlots += scheduled.length;
      habitsCompleted +=
          scheduled.where((h) => h.isCompletedOnDate(d)).length;
      d = d.add(const Duration(days: 1));
    }

    final pct = scheduledSlots > 0 ? habitsCompleted / scheduledSlots : 0.0;
    return _MonthlyStats(
      habitsCompleted: habitsCompleted,
      completionPct: pct.clamp(0.0, 1.0),
    );
  }

  Future<void> _shareCard(String monthLabel) async {
    final ok = await ExportService.shareWidgetImage(
      _recapCardKey,
      filename: 'elora_recap_${_month.year}_${_month.month}.png',
      text: 'My $monthLabel Personal Growth Recap on ELORA — BECOME BETTER EVERY DAY.',
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not generate recap card')),
      );
    }
  }
}

class _MonthlyStats {
  final int habitsCompleted;
  final double completionPct;
  const _MonthlyStats({
    required this.habitsCompleted,
    required this.completionPct,
  });
}

class _RecapMetric extends StatelessWidget {
  final String value;
  final String label;
  const _RecapMetric({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: GoogleFonts.raleway(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.75),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
