import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/gamification_provider.dart';
import '../../providers/user_provider.dart';
import '../../core/constants/app_constants.dart';
import '../../widgets/xp_progress_bar.dart';
import '../../widgets/rank_badge.dart';

class GamificationScreen extends StatelessWidget {
  const GamificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gamProv = context.watch<GamificationProvider>();
    final userProv = context.watch<UserProvider>();
    final user = userProv.user;
    final unlocked = gamProv.unlockedCollectibles;
    final locked = gamProv.lockedCollectibles;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ranks & Collectibles'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (user != null) ...[
            XpProgressBar(user: user),
            const SizedBox(height: 16),
          ],

          // Rank Progression Ladder
          Text('Rank Progression',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            'Lifetime XP never decreases and earned ranks are permanent.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: AppConstants.rankOrder.map((rank) {
                final req = AppConstants.rankThresholds[rank] ?? 0;
                final reached = (user?.xp ?? 0) >= req;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Opacity(
                    opacity: reached ? 1.0 : 0.4,
                    child: RankBadge(rankName: rank),
                  ),
                );
              }).toList(),
            ),
          ),

          if (user != null && user.rankHistory.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Rank History',
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: user.rankHistory
                          .map((r) => RankBadge(rankName: r, compact: true))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 22),
          Text(
            'Unlocked Collectibles (${unlocked.length}/${gamProv.totalCount})',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 10),
          if (unlocked.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Complete habits and challenges to unlock permanent collectibles!',
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.05,
              ),
              itemCount: unlocked.length,
              itemBuilder: (_, i) {
                final item = unlocked[i];
                return _CollectibleCard(item: item, unlocked: true);
              },
            ),

          const SizedBox(height: 22),
          Text(
            'Locked Collectibles (${locked.length})',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.05,
            ),
            itemCount: locked.length,
            itemBuilder: (_, i) {
              final item = locked[i];
              return _CollectibleCard(item: item, unlocked: false);
            },
          ),
        ],
      ),
    );
  }
}

class _CollectibleCard extends StatelessWidget {
  final dynamic item;
  final bool unlocked;
  const _CollectibleCard({required this.item, required this.unlocked});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(item.emoji, style: const TextStyle(fontSize: 48)),
                const SizedBox(height: 10),
                Text(
                  item.name,
                  style: GoogleFonts.raleway(
                      fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  item.description,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                Chip(label: Text('Requirement: ${item.unlockRequirement}')),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close')),
            ],
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Opacity(
                opacity: unlocked ? 1.0 : 0.35,
                child: Text(item.emoji, style: const TextStyle(fontSize: 34)),
              ),
              const SizedBox(height: 8),
              Text(
                item.name,
                style: GoogleFonts.raleway(
                    fontSize: 13, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                unlocked ? item.rarityLevel.toUpperCase() : item.unlockRequirement,
                style: TextStyle(
                  fontSize: 10,
                  color: unlocked
                      ? colorScheme.primary
                      : colorScheme.onSurface.withOpacity(0.55),
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
