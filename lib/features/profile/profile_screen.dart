import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/user_provider.dart';
import '../../providers/habit_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/garden_provider.dart';
import '../../providers/gamification_provider.dart';
import '../../models/user_model.dart';
import '../../widgets/avatar_widget.dart';
import '../../widgets/rank_badge.dart';
import '../../widgets/xp_progress_bar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const List<String> _bannerColors = [
    '1B4332',
    '2D6A4F',
    '795548',
    '1B3A5C',
    '6B4E71',
    '2D3436',
  ];

  @override
  Widget build(BuildContext context) {
    final userProv = context.watch<UserProvider>();
    final habitProv = context.watch<HabitProvider>();
    final challengeProv = context.watch<ChallengeProvider>();
    final gardenProv = context.watch<GardenProvider>();
    final gamProv = context.watch<GamificationProvider>();
    final user = userProv.user;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final bannerHex = user.backgroundColorHex.replaceAll('#', '');
    final bannerColor =
        Color(int.tryParse('FF$bannerHex', radix: 16) ?? 0xFF1B4332);

    final pinnedBadges = user.pinnedBadgeIds
        .map((id) => gamProv.getCollectible(id))
        .where((c) => c != null && c.isUnlocked)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome_outlined),
            tooltip: 'Monthly Recap',
            onPressed: () => context.push('/monthly-recap'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          // Customizable Profile Banner Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [bannerColor, bannerColor.withOpacity(0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.palette_outlined,
                          color: Colors.white, size: 20),
                      tooltip: 'Profile Background',
                      onPressed: () => _pickBannerColor(context, userProv),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined,
                          color: Colors.white, size: 20),
                      tooltip: 'Customize Avatar & Profile',
                      onPressed: () => _openAvatarCustomizer(context, user),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => _openAvatarCustomizer(context, user),
                  child: IllustratedAvatarWidget(
                    avatarId: user.avatarId,
                    config: user.avatarConfig,
                    size: 92,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user.name,
                  style: GoogleFonts.raleway(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.profileBio,
                  style: GoogleFonts.lato(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.85),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${user.rankName} • Lv. ${user.level}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _showRankUpShowcase(context, user),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${user.xp} XP ✨',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          XpProgressBar(user: user),
          const SizedBox(height: 16),

          // Stats Grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.0,
            children: [
              _StatBox(
                icon: '✅',
                value: '${user.totalHabitsCompleted}',
                label: 'Habits Completed',
              ),
              _StatBox(
                icon: '🏆',
                value: '${challengeProv.completedChallenges.length}',
                label: 'Challenges Done',
              ),
              _StatBox(
                icon: '🔥',
                value: '${habitProv.longestEverStreak}d',
                label: 'Longest Streak',
              ),
              _StatBox(
                icon: '🌱',
                value: '${gardenProv.allPlants.length}',
                label: 'Garden Plants',
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Favourite Pinned Badges (up to 3)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Favourite Badges (${pinnedBadges.length}/3)',
                  style: Theme.of(context).textTheme.headlineSmall),
              TextButton(
                onPressed: () => context.push('/achievements'),
                child: const Text('All Collectibles'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (pinnedBadges.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Unlock badges below and tap any unlocked badge to pin up to 3 favourites here.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            )
          else
            Row(
              children: pinnedBadges
                  .map((b) => Expanded(
                        child: Card(
                          margin: const EdgeInsets.only(right: 8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Column(
                              children: [
                                Text(b!.emoji,
                                    style: const TextStyle(fontSize: 28)),
                                const SizedBox(height: 4),
                                Text(
                                  b.name,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600),
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ))
                  .toList(),
            ),

          const SizedBox(height: 20),

          // Garden Showcase
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Garden Showcase',
                  style: Theme.of(context).textTheme.headlineSmall),
              TextButton(
                onPressed: () => context.go('/garden'),
                child: const Text('Visit Garden'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: gardenProv.allPlants.isEmpty
                  ? const Text('Plant flowers and trees in your Virtual Garden!')
                  : Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: gardenProv.allPlants
                          .take(8)
                          .map((p) => Chip(
                                label: Text(
                                    '${p.emoji} ${p.displayName} (${p.growthStageLabel})'),
                              ))
                          .toList(),
                    ),
            ),
          ),

          const SizedBox(height: 20),

          // Complete Badge Collection (tap unlocked to pin)
          Text('Badge Collection (Tap unlocked to pin)',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: gamProv.allCollectibles.map((c) {
              final isPinned = user.pinnedBadgeIds.contains(c.id);
              return FilterChip(
                avatar: Opacity(
                  opacity: c.isUnlocked ? 1.0 : 0.35,
                  child: Text(c.emoji),
                ),
                label: Text(c.name),
                selected: isPinned,
                onSelected: c.isUnlocked
                    ? (_) => userProv.togglePinBadge(c.id)
                    : null,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _pickBannerColor(BuildContext context, UserProvider userProv) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Profile Background',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              children: _bannerColors.map((hex) {
                return GestureDetector(
                  onTap: () {
                    userProv.updateProfile(backgroundColorHex: hex);
                    Navigator.pop(ctx);
                  },
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: Color(int.parse('0xFF$hex')),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _showRankUpShowcase(BuildContext context, UserModel user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.6, end: 1.0),
              duration: const Duration(milliseconds: 600),
              curve: Curves.elasticOut,
              builder: (_, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: RankBadge(rankName: user.rankName),
            ),
            const SizedBox(height: 14),
            Text(
              'Level ${user.level}',
              style: GoogleFonts.raleway(
                  fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text('${user.xp} Lifetime XP • ${user.xpToNextRank} XP to ${user.nextRankName}'),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  void _openAvatarCustomizer(BuildContext context, UserModel user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _AvatarCustomizerSheet(user: user),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String icon;
  final String value;
  final String label;
  const _StatBox({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: GoogleFonts.raleway(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                  Text(label,
                      style: Theme.of(context).textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarCustomizerSheet extends StatefulWidget {
  final UserModel user;
  const _AvatarCustomizerSheet({required this.user});

  @override
  State<_AvatarCustomizerSheet> createState() => _AvatarCustomizerSheetState();
}

class _AvatarCustomizerSheetState extends State<_AvatarCustomizerSheet> {
  late TextEditingController _nameCtrl;
  late TextEditingController _bioCtrl;
  late String _avatarId;
  late Map<String, String> _cfg;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.user.name);
    _bioCtrl = TextEditingController(text: widget.user.profileBio);
    _avatarId = widget.user.avatarId;
    _cfg = Map.from(widget.user.avatarConfig);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      builder: (ctx, ctrl) => ListView(
        controller: ctrl,
        padding: const EdgeInsets.all(18),
        children: [
          Center(
            child: IllustratedAvatarWidget(
              avatarId: _avatarId,
              config: _cfg,
              size: 96,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Username'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _bioCtrl,
            decoration: const InputDecoration(labelText: 'Bio'),
          ),
          const SizedBox(height: 16),
          Text('14 Preset Illustrated Avatars (Inclusive)',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SizedBox(
            height: 86,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: AvatarCatalog.presets.length,
              itemBuilder: (_, i) {
                final preset = AvatarCatalog.presets[i];
                final selected = preset.id == _avatarId;
                return GestureDetector(
                  onTap: () => setState(() {
                    _avatarId = preset.id;
                    _cfg = Map.from(preset.defaultConfig);
                  }),
                  child: Container(
                    width: 70,
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        IllustratedAvatarWidget(
                          avatarId: preset.id,
                          config: preset.defaultConfig,
                          size: 52,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          preset.styleTag,
                          style: const TextStyle(fontSize: 9.5),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          _optionRow('Skin Tone', 'skinTone', AvatarCatalog.skinTones.keys.toList()),
          _optionRow('Hairstyle', 'hairStyle', [
            'shortFade', 'crew', 'parted', 'curlyTop',
            'longWave', 'ponytail', 'sleekBob', 'curlyCrown', 'bun',
          ]),
          _optionRow('Hair Color', 'hairColor', AvatarCatalog.hairColors.keys.toList()),
          _optionRow('Outfit', 'outfit', AvatarCatalog.outfitColors.keys.toList()),
          _optionRow('Glasses', 'glasses', ['none', 'round', 'square']),
          _optionRow('Headwear', 'cap', ['none', 'cap', 'beanie']),
          _optionRow('Headphones', 'headphones', ['none', 'overEar']),
          _optionRow('Accessory', 'accessory', ['none', 'tie', 'leafPin', 'pearl']),
          _optionRow('Background', 'background', AvatarCatalog.bgColors.keys.toList()),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: () async {
              await context.read<UserProvider>().updateProfile(
                    name: _nameCtrl.text.trim().isEmpty
                        ? widget.user.name
                        : _nameCtrl.text.trim(),
                    profileBio: _bioCtrl.text.trim(),
                    avatarId: _avatarId,
                    avatarConfig: _cfg,
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save Avatar & Profile'),
          ),
        ],
      ),
    );
  }

  Widget _optionRow(String label, String key, List<String> values) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          children: values.map((v) {
            return ChoiceChip(
              label: Text(v, style: const TextStyle(fontSize: 11)),
              selected: _cfg[key] == v,
              onSelected: (_) => setState(() => _cfg[key] = v),
            );
          }).toList(),
        ),
      ],
    );
  }
}
