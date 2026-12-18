import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/challenge_model.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/habit_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/garden_provider.dart';
import '../../providers/gamification_provider.dart';

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final challengeProv = context.watch<ChallengeProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Challenges'),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome_outlined),
            tooltip: 'Challenge Templates',
            onPressed: () => _showTemplatesSheet(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: colorScheme.primary,
          unselectedLabelColor: colorScheme.onSurface.withOpacity(0.55),
          indicatorColor: colorScheme.primary,
          tabs: [
            Tab(text: 'Active (${challengeProv.activeChallenges.length})'),
            Tab(text: 'Upcoming (${challengeProv.upcomingChallenges.length})'),
            Tab(text: 'Completed (${challengeProv.completedChallenges.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildList(
            context,
            challengeProv.activeChallenges,
            emptyTitle: 'No active challenges',
            emptySubtitle:
                'Start a predefined template or build your own personal challenge.',
          ),
          _buildList(
            context,
            challengeProv.upcomingChallenges,
            emptyTitle: 'No upcoming challenges',
            emptySubtitle:
                'Schedule a future start date when creating a challenge.',
          ),
          _buildList(
            context,
            challengeProv.completedChallenges,
            emptyTitle: 'No completed challenges yet',
            emptySubtitle:
                'Finish an active challenge to earn bonus XP and collectibles.',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/challenges/add'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Challenge'),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<ChallengeModel> items, {
    required String emptyTitle,
    required String emptySubtitle,
  }) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🎯', style: TextStyle(fontSize: 52)),
              const SizedBox(height: 14),
              Text(emptyTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(emptySubtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () => _showTemplatesSheet(context),
                    child: const Text('Templates'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () => context.push('/challenges/add'),
                    child: const Text('Create Custom'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: items.length,
      itemBuilder: (ctx, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _ChallengeTile(
          challenge: items[i],
          onToggleToday: () => _toggleToday(items[i]),
          onMenuAction: (action) => _handleMenu(items[i], action),
        ),
      ),
    );
  }

  Future<void> _toggleToday(ChallengeModel c) async {
    final habitProv = context.read<HabitProvider>();
    final linkedHabits = habitProv.allHabits
        .where((h) => h.linkedChallengeIds.contains(c.id))
        .map((h) => h.id)
        .toList();

    final xp = await context
        .read<ChallengeProvider>()
        .toggleTodayComplete(c.id, linkedHabitIds: linkedHabits);

    if (xp > 0 && mounted) {
      final userProv = context.read<UserProvider>();
      await userProv.addXP(xp);
      if (c.isCompleted) {
        await userProv.incrementChallengesCompleted();
      }
      await context.read<GardenProvider>().onHabitsCompleted(2);
      final user = userProv.user;
      if (user != null) {
        await context.read<GamificationProvider>().checkAndUnlockCollectibles(
              totalXP: user.xp,
              streak: habitProv.currentBestStreak,
              totalHabitsCompleted: user.totalHabitsCompleted,
              rankName: user.rankName,
              challengesCompleted: user.totalChallengesCompleted,
              fullyGrownPlants: context.read<GardenProvider>().fullyGrownCount,
            );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('+$xp XP earned for ${c.name}!')),
        );
      }
    }
  }

  Future<void> _handleMenu(ChallengeModel c, String action) async {
    final prov = context.read<ChallengeProvider>();
    switch (action) {
      case 'edit':
        context.push('/challenges/edit/${c.id}');
        break;
      case 'pause':
        await prov.pauseChallenge(c.id);
        break;
      case 'resume':
        await prov.resumeChallenge(c.id);
        break;
      case 'complete':
        final xp = await prov.completeWholeChallenge(c.id);
        if (xp > 0 && mounted) {
          await context.read<UserProvider>().addXP(xp);
          await context.read<UserProvider>().incrementChallengesCompleted();
        }
        break;
      case 'notes':
        _editNotesDialog(c);
        break;
      case 'delete':
        await prov.deleteChallenge(c.id);
        break;
    }
  }

  void _editNotesDialog(ChallengeModel c) {
    final ctrl = TextEditingController(text: c.notes);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('${c.emoji} Personal Notes'),
        content: TextField(
          controller: ctrl,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Write reflections, milestones, or reminders...',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              c.notes = ctrl.text.trim();
              context.read<ChallengeProvider>().updateChallenge(c);
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showTemplatesSheet(BuildContext context) {
    final templates = ChallengeProvider.templates;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(16),
          children: [
            Text('Predefined Templates',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Start a ready-made challenge immediately or customize it.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            ...templates.map((t) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading:
                        Text(t.emoji, style: const TextStyle(fontSize: 28)),
                    title: Text(t.name,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      '${t.category} • ${t.totalDays} days • ${t.dailyTarget.toInt()} ${t.unit}/day',
                    ),
                    trailing: ElevatedButton(
                      onPressed: () async {
                        await context
                            .read<ChallengeProvider>()
                            .addChallenge(t);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('Start'),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _ChallengeTile extends StatelessWidget {
  final ChallengeModel challenge;
  final VoidCallback onToggleToday;
  final ValueChanged<String> onMenuAction;

  const _ChallengeTile({
    required this.challenge,
    required this.onToggleToday,
    required this.onMenuAction,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final doneToday = challenge.isCompletedOnDate(DateTime.now());
    final color = challenge.color;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(challenge.emoji,
                        style: const TextStyle(fontSize: 24)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              challenge.name,
                              style: GoogleFonts.raleway(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (challenge.isPaused)
                            Container(
                              margin: const EdgeInsets.only(left: 6),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: colorScheme.outline.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text('Paused',
                                  style: TextStyle(fontSize: 10)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${challenge.category} • Target: ${challenge.dailyTarget.toInt()} ${challenge.unit}/day',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: onMenuAction,
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    if (challenge.isPaused)
                      const PopupMenuItem(
                          value: 'resume', child: Text('Resume'))
                    else if (!challenge.isCompleted)
                      const PopupMenuItem(
                          value: 'pause', child: Text('Pause')),
                    const PopupMenuItem(
                        value: 'notes', child: Text('Personal Notes')),
                    if (!challenge.isCompleted)
                      const PopupMenuItem(
                          value: 'complete',
                          child: Text('Mark Challenge Complete')),
                    const PopupMenuItem(
                      value: 'delete',
                      child:
                          Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              ],
            ),
            if (challenge.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(challenge.description,
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: challenge.progress,
                minHeight: 7,
                backgroundColor: color.withOpacity(0.12),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${challenge.completedDays}/${challenge.totalDays} days • ${(challenge.progress * 100).round()}% • 🔥 ${challenge.currentStreak}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (challenge.isCurrentlyActive)
                  ElevatedButton.icon(
                    onPressed: onToggleToday,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          doneToday ? colorScheme.secondary : color,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                    ),
                    icon: Icon(
                      doneToday ? Icons.check_circle : Icons.check_rounded,
                      size: 16,
                    ),
                    label: Text(doneToday ? 'Done Today' : 'Complete Day'),
                  ),
              ],
            ),
            if (challenge.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '📝 ${challenge.notes}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
