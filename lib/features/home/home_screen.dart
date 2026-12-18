import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../providers/habit_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/tracker_provider.dart';
import '../../providers/gamification_provider.dart';
import '../../providers/garden_provider.dart';
import '../../core/theme/theme_provider.dart';
import '../../models/habit_model.dart';
import '../../models/challenge_model.dart';
import '../../services/widget_service.dart';
import '../../widgets/habit_card.dart';
import '../../widgets/xp_progress_bar.dart';
import '../../widgets/avatar_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final habitProvider = context.watch<HabitProvider>();
    final userProvider = context.watch<UserProvider>();
    final challengeProvider = context.watch<ChallengeProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final user = userProvider.user;

    final todaysHabits = habitProvider.todaysHabits;
    final completionRate = habitProvider.todayCompletionRate;
    final activeChallenges = challengeProvider.runningChallenges;

    return Scaffold(
      appBar: _buildAppBar(context, user, colorScheme, textTheme),
      body: RefreshIndicator(
        color: colorScheme.primary,
        onRefresh: () async {
          await habitProvider.refresh();
          await _syncWidgets();
          if (mounted) setState(() {});
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (user != null) XpProgressBar(user: user),
              const SizedBox(height: 16),

              _ProgressCard(
                completionRate: completionRate,
                completedCount: habitProvider.completedTodayHabits.length,
                totalCount: todaysHabits.length,
                streak: habitProvider.currentBestStreak,
              ),
              const SizedBox(height: 16),

              // Quick feature shortcuts: Custom Tracker Studio & Monthly Recap
              Row(
                children: [
                  Expanded(
                    child: _QuickActionChip(
                      icon: Icons.tune_rounded,
                      label: 'Tracker Studio',
                      onTap: () => context.push('/tracker-studio'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionChip(
                      icon: Icons.auto_awesome_rounded,
                      label: 'Monthly Recap',
                      onTap: () => context.push('/monthly-recap'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              _SectionHeader(
                title: "Today's Habits",
                action: 'Manage All',
                onAction: () => context.push('/habits'),
              ),
              const SizedBox(height: 10),
              if (todaysHabits.isEmpty)
                _EmptyHabitsState(onAdd: () => context.push('/habits/add'))
              else
                ...todaysHabits.map((habit) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: HabitCard(
                        habit: habit,
                        onTap: () => context.push('/habits/edit/${habit.id}'),
                        onToggle: () => _handleHabitAction(habit),
                        onLogAmount: (val) =>
                            _handleHabitAction(habit, amount: val),
                      ),
                    )),

              const SizedBox(height: 20),

              if (activeChallenges.isNotEmpty) ...[
                _SectionHeader(
                  title: 'Active Challenges',
                  action: 'View All',
                  onAction: () => context.go('/challenges'),
                ),
                const SizedBox(height: 10),
                ...activeChallenges.take(2).map((c) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ChallengePreviewCard(challenge: c),
                    )),
                const SizedBox(height: 20),
              ] else ...[
                _SectionHeader(
                  title: 'Active Challenges',
                  action: 'Explore',
                  onAction: () => context.go('/challenges'),
                ),
                const SizedBox(height: 10),
                _EmptyChallengePreview(
                  onExplore: () => context.go('/challenges'),
                ),
                const SizedBox(height: 20),
              ],

              _SectionHeader(
                title: 'Weekly Progress',
                action: 'Calendar',
                onAction: () => context.go('/calendar'),
              ),
              const SizedBox(height: 10),
              _WeeklyOverview(habitProvider: habitProvider),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/habits/add'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Quick Habit'),
      ),
    );
  }

  Future<void> _handleHabitAction(HabitModel habit, {double? amount}) async {
    final habitProv = context.read<HabitProvider>();
    final userProv = context.read<UserProvider>();
    final gardenProv = context.read<GardenProvider>();

    final xp = amount != null
        ? await habitProv.markCompleteOnDate(habit.id, DateTime.now(), amount)
        : await habitProv.toggleCompletion(habit.id);

    if (xp > 0) {
      final ranked = await userProv.addXP(xp);
      await userProv.incrementHabitsCompleted();
      await userProv.updateLongestStreak(habitProv.longestEverStreak);
      await gardenProv.onHabitsCompleted(1);
      await _checkCollectibles();
      if (ranked && mounted) _showRankUpDialog();
    }
    await _syncWidgets();
  }

  Future<void> _syncWidgets() async {
    final habitProv = context.read<HabitProvider>();
    final userProv = context.read<UserProvider>();
    final challengeProv = context.read<ChallengeProvider>();
    final trackerProv = context.read<TrackerProvider>();
    final themeProv = context.read<ThemeProvider>();
    final user = userProv.user;
    if (user == null) return;

    await WidgetService.syncAllWidgets(
      todaysHabits: habitProv.todaysHabits,
      completionRate: habitProv.todayCompletionRate,
      bestStreak: habitProv.currentBestStreak,
      xp: user.xp,
      rankName: user.rankName,
      activeChallenge: challengeProv.runningChallenges.isNotEmpty
          ? challengeProv.runningChallenges.first
          : null,
      selectedTracker: trackerProv.activeTrackers.isNotEmpty
          ? trackerProv.activeTrackers.first
          : null,
      widgetAppearance: themeProv.widgetAppearance,
      weekRates: habitProv
          .weeklyProgress()
          .map((k, v) => MapEntry(k, v / 100.0)),
    );
  }

  AppBar _buildAppBar(BuildContext context, user, ColorScheme colorScheme,
      TextTheme textTheme) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    final date = DateFormat('EEEE, MMMM d').format(DateTime.now());
    final name = (user?.name as String?)?.isNotEmpty == true
        ? ', ${user!.name}'
        : '';

    return AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$greeting$name',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            date,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.emoji_events_outlined),
          tooltip: 'Collectibles & Ranks',
          onPressed: () => context.push('/achievements'),
        ),
        GestureDetector(
          onTap: () => context.go('/profile'),
          child: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: user != null
                ? IllustratedAvatarWidget(
                    avatarId: user.avatarId,
                    config: user.avatarConfig,
                    size: 38,
                  )
                : CircleAvatar(
                    radius: 19,
                    backgroundColor: colorScheme.primary.withOpacity(0.15),
                    child: Text('E',
                        style: TextStyle(color: colorScheme.primary)),
                  ),
          ),
        ),
      ],
    );
  }

  Future<void> _checkCollectibles() async {
    final user = context.read<UserProvider>().user;
    final habitProvider = context.read<HabitProvider>();
    final gardenProvider = context.read<GardenProvider>();
    if (user == null) return;
    await context.read<GamificationProvider>().checkAndUnlockCollectibles(
          totalXP: user.xp,
          streak: habitProvider.currentBestStreak,
          totalHabitsCompleted: user.totalHabitsCompleted,
          rankName: user.rankName,
          challengesCompleted: user.totalChallengesCompleted,
          fullyGrownPlants: gardenProvider.fullyGrownCount,
          totalHabitsCreated: habitProvider.allHabits.length,
          totalGardenPlants: gardenProvider.allPlants.length,
        );
  }

  void _showRankUpDialog() {
    final user = context.read<UserProvider>().user;
    if (user == null) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('✨', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              'Level & Rank Progress!',
              style: GoogleFonts.raleway(
                  fontSize: 20, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Level ${user.level} • ${user.rankName}',
              style: GoogleFonts.lato(fontSize: 15),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Keep Growing'),
          ),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colorScheme.outline.withOpacity(0.45)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: colorScheme.primary),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final double completionRate;
  final int completedCount;
  final int totalCount;
  final int streak;

  const _ProgressCard({
    required this.completionRate,
    required this.completedCount,
    required this.totalCount,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircularPercentIndicator(
              radius: 44,
              lineWidth: 8,
              percent: completionRate.clamp(0.0, 1.0),
              center: Text(
                '${(completionRate * 100).round()}%',
                style: GoogleFonts.raleway(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.primary,
                ),
              ),
              progressColor: colorScheme.primary,
              backgroundColor: colorScheme.primary.withOpacity(0.12),
              circularStrokeCap: CircularStrokeCap.round,
              animation: true,
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Today's Progress",
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    totalCount == 0
                        ? 'Add your first habit to begin'
                        : completionRate >= 1.0
                            ? 'All $totalCount habits complete!'
                            : '$completedCount of $totalCount completed today',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text('🔥', style: TextStyle(fontSize: 14)),
                      const SizedBox(width: 4),
                      Text(
                        '$streak day streak',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.primary,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.title,
    required this.action,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        if (action.isNotEmpty)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              action,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

class _EmptyHabitsState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyHabitsState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text('🌱', style: TextStyle(fontSize: 44)),
            const SizedBox(height: 12),
            Text(
              'Begin your daily routine',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Create a custom habit like drinking water, reading, walking, or coding — and watch your garden grow.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Create First Habit'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyChallengePreview extends StatelessWidget {
  final VoidCallback onExplore;
  const _EmptyChallengePreview({required this.onExplore});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const CircleAvatar(
          child: Text('🎯'),
        ),
        title: const Text('No active challenge yet'),
        subtitle: const Text('Start a 7, 21, or 30-day growth challenge'),
        trailing: TextButton(
          onPressed: onExplore,
          child: const Text('Start'),
        ),
      ),
    );
  }
}

class _ChallengePreviewCard extends StatelessWidget {
  final ChallengeModel challenge;
  const _ChallengePreviewCard({required this.challenge});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: challenge.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(challenge.emoji,
                    style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    challenge.name,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: challenge.progress.clamp(0.0, 1.0),
                      backgroundColor: colorScheme.primary.withOpacity(0.12),
                      color: colorScheme.primary,
                      minHeight: 5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${challenge.completedDays}/${challenge.totalDays} days • ${challenge.remainingDays} days left',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyOverview extends StatelessWidget {
  final HabitProvider habitProvider;
  const _WeeklyOverview({required this.habitProvider});

  @override
  Widget build(BuildContext context) {
    final weekly = habitProvider.weeklyProgress();
    final colorScheme = Theme.of(context).colorScheme;
    final today = DateTime.now().weekday;
    const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(7, (i) {
            final label = dayLabels[i];
            final pct = (weekly[label] ?? 0) / 100.0;
            final isToday = i + 1 == today;
            return Column(
              children: [
                Text(
                  '${(pct * 100).round()}%',
                  style: TextStyle(
                    fontSize: 10,
                    color: colorScheme.onSurface.withOpacity(0.55),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 30,
                  height: 60,
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOut,
                      width: 30,
                      height: 60 * pct,
                      decoration: BoxDecoration(
                        color: pct >= 1.0
                            ? colorScheme.primary
                            : colorScheme.primary.withOpacity(0.45),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                    color: isToday
                        ? colorScheme.primary
                        : colorScheme.onSurface.withOpacity(0.55),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
