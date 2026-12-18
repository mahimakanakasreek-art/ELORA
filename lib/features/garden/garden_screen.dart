import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/garden_plant_model.dart';
import '../../models/garden_space_model.dart';
import '../../providers/garden_provider.dart';
import '../../providers/user_provider.dart';
import '../../core/constants/app_constants.dart';
import '../../services/export_service.dart';

class GardenScreen extends StatefulWidget {
  const GardenScreen({super.key});

  @override
  State<GardenScreen> createState() => _GardenScreenState();
}

class _GardenScreenState extends State<GardenScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ambientCtrl;
  final GlobalKey _gardenCaptureKey = GlobalKey();
  String? _movingItemId;
  bool _movingIsDecoration = false;

  @override
  void initState() {
    super.initState();
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _ambientCtrl.dispose();
    super.dispose();
  }

  List<Color> _styleGradient(GardenSpaceModel space) {
    final isNight = space.lightingMode == 'night' ||
        (space.lightingMode == 'auto' &&
            (DateTime.now().hour >= 19 || DateTime.now().hour < 6));
    final isSunset = space.lightingMode == 'sunset';

    if (isNight) {
      return const [Color(0xFF0F1D1A), Color(0xFF1A2F2A)];
    }
    if (isSunset) {
      return const [Color(0xFF4A3B47), Color(0xFF8C6D62)];
    }

    switch (space.style) {
      case 'Japanese Zen':
        return const [Color(0xFFEBE6DC), Color(0xFFD5DCCF)];
      case 'Tropical':
        return const [Color(0xFFCDEBD8), Color(0xFFA7D7B8)];
      case 'Minimal Modern':
        return const [Color(0xFFF3F3F0), Color(0xFFE5E7E2)];
      case 'Dark Luxury':
        return const [Color(0xFF1A1E1C), Color(0xFF2B332F)];
      case 'Fantasy':
        return const [Color(0xFFDFD5EC), Color(0xFFC4DFD7)];
      case 'Seasonal':
        switch (space.season) {
          case 'autumn':
            return const [Color(0xFFF3DFC8), Color(0xFFE2C3A3)];
          case 'winter':
            return const [Color(0xFFE2ECF2), Color(0xFFC8D8E4)];
          case 'summer':
            return const [Color(0xFFE4F0C8), Color(0xFFBBD9A2)];
          default:
            return const [Color(0xFFF4E6EA), Color(0xFFD6E8D4)];
        }
      case 'Forest':
      default:
        return const [Color(0xFFDCEAD7), Color(0xFFBDD4B7)];
    }
  }

  bool _isDarkStyle(GardenSpaceModel space) {
    return space.style == 'Dark Luxury' ||
        space.lightingMode == 'night' ||
        (space.lightingMode == 'auto' &&
            (DateTime.now().hour >= 19 || DateTime.now().hour < 6));
  }

  @override
  Widget build(BuildContext context) {
    final gardenProv = context.watch<GardenProvider>();
    final userProv = context.watch<UserProvider>();
    final space = gardenProv.activeSpace;
    final gradient = _styleGradient(space);
    final darkBg = _isDarkStyle(space);
    final textColor = darkBg ? Colors.white : const Color(0xFF1B4332);

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: () => _showSpaceSwitcher(context),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(space.name),
              const SizedBox(width: 4),
              const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_outlined),
            tooltip: 'Garden Collection Book',
            onPressed: () => _showCollectionBook(context, userProv.xp),
          ),
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Customize Garden',
            onPressed: () => _showStyleCustomizer(context),
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Share Garden',
            onPressed: () => _shareGarden(),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_movingItemId != null)
            Container(
              width: double.infinity,
              color: Theme.of(context).colorScheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tap any empty slot to move item here',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _movingItemId = null),
                    child: const Text('Cancel',
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),

          // Summary Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${space.style} • ${space.season.toUpperCase()}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  '${gardenProv.plants.length} plants • Avg growth ${gardenProv.totalGrowthProgress}%',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),

          // Interactive Garden Canvas
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: RepaintBoundary(
                key: _gardenCaptureKey,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: gradient,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Theme.of(context)
                          .colorScheme
                          .outline
                          .withOpacity(0.4),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      // Ambient animated petals / fireflies / butterflies
                      if (space.petalsEnabled || space.firefliesEnabled)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: AnimatedBuilder(
                              animation: _ambientCtrl,
                              builder: (_, __) => CustomPaint(
                                painter: _AmbientGardenPainter(
                                  progress: _ambientCtrl.value,
                                  showPetals: space.petalsEnabled,
                                  showFireflies: space.firefliesEnabled &&
                                      (darkBg || space.style == 'Fantasy'),
                                  season: space.season,
                                ),
                              ),
                            ),
                          ),
                        ),

                      // Interactive Grid of 20 garden slots (4x5)
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'ELORA • ${space.name}',
                                  style: GoogleFonts.raleway(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.5,
                                    color: textColor.withOpacity(0.75),
                                  ),
                                ),
                                Text(
                                  darkBg ? '🌙' : '🦋',
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Expanded(
                              child: GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 4,
                                  mainAxisSpacing: 10,
                                  crossAxisSpacing: 10,
                                  childAspectRatio: 0.92,
                                ),
                                itemCount: GardenProvider.maxSlots,
                                itemBuilder: (_, slot) => _buildSlot(
                                  context,
                                  slot,
                                  gardenProv,
                                  userProv,
                                  darkBg,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlot(
    BuildContext context,
    int slot,
    GardenProvider gardenProv,
    UserProvider userProv,
    bool darkBg,
  ) {
    final plant = gardenProv.plantAtSlot(slot);
    final deco = gardenProv.decorationAtSlot(slot);

    if (plant != null) {
      return GestureDetector(
        onTap: () => _showPlantSheet(context, plant),
        child: AnimatedBuilder(
          animation: _ambientCtrl,
          builder: (_, child) {
            final sway = sin(_ambientCtrl.value * 2 * pi + slot) * 0.03;
            return Transform.rotate(angle: sway, child: child);
          },
          child: Container(
            decoration: BoxDecoration(
              color: (darkBg ? Colors.white : Colors.white).withOpacity(0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Transform.scale(
                  scale: plant.scale,
                  child: Text(plant.emoji, style: const TextStyle(fontSize: 28)),
                ),
                const SizedBox(height: 3),
                Text(
                  plant.displayName,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: darkBg ? Colors.white : const Color(0xFF1B4332),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                SizedBox(
                  width: 36,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: plant.growthProgress / 100.0,
                      minHeight: 3,
                      backgroundColor: Colors.black12,
                      color: const Color(0xFF2D6A4F),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (deco != null) {
      return GestureDetector(
        onTap: () => _showDecorationSheet(context, deco),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.scale(
                scale: deco.scale,
                child: Text(deco.emoji, style: const TextStyle(fontSize: 26)),
              ),
              const SizedBox(height: 2),
              Text(
                deco.label,
                style: TextStyle(
                  fontSize: 8.5,
                  color: darkBg ? Colors.white70 : const Color(0xFF2D6A4F),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () async {
        if (_movingItemId != null) {
          if (_movingIsDecoration) {
            await gardenProv.moveDecoration(_movingItemId!, slot);
          } else {
            await gardenProv.movePlant(_movingItemId!, slot);
          }
          setState(() => _movingItemId = null);
          return;
        }
        _showAddToSlotSheet(context, slot, userProv.xp);
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: (darkBg ? Colors.white : const Color(0xFF1B4332))
                .withOpacity(_movingItemId != null ? 0.5 : 0.14),
            width: _movingItemId != null ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: Icon(
            _movingItemId != null ? Icons.arrow_downward_rounded : Icons.add,
            size: 16,
            color: (darkBg ? Colors.white : const Color(0xFF1B4332))
                .withOpacity(0.35),
          ),
        ),
      ),
    );
  }

  void _showAddToSlotSheet(BuildContext context, int slot, int userXp) {
    final gardenProv = context.read<GardenProvider>();
    final challengesDone =
        context.read<UserProvider>().user?.totalChallengesCompleted ?? 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DefaultTabController(
        length: 2,
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.65,
          child: Column(
            children: [
              const TabBar(
                tabs: [
                  Tab(text: 'Flowers & Trees'),
                  Tab(text: 'Decorations'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.9,
                      ),
                      itemCount: PlantType.values.length,
                      itemBuilder: (_, i) {
                        final type = PlantType.values[i];
                        final unlocked = gardenProv.isPlantTypeUnlocked(
                          type,
                          userXp,
                          challengesCompleted: challengesDone,
                        );
                        final dummy = GardenPlantModel(
                            id: '', type: type, slotIndex: 0);
                        final reqXp = GardenPlantModel.xpRequirementFor(type);

                        return InkWell(
                          onTap: unlocked
                              ? () async {
                                  await gardenProv.addPlant(type, slot);
                                  if (ctx.mounted) Navigator.pop(ctx);
                                }
                              : null,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: unlocked
                                  ? Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withOpacity(0.08)
                                  : Colors.grey.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Opacity(
                                  opacity: unlocked ? 1.0 : 0.4,
                                  child: Text(dummy.fullEmoji,
                                      style: const TextStyle(fontSize: 28)),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  dummy.displayName,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600),
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (!unlocked)
                                  Text(
                                    '🔒 $reqXp XP',
                                    style: const TextStyle(
                                        fontSize: 10, color: Colors.grey),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        _decoOption(ctx, gardenProv, slot, 'pathway', '🪨',
                            'Stone Pathway', 'Serene stepping stones'),
                        _decoOption(ctx, gardenProv, slot, 'pond', '🪷',
                            'Koi Pond', 'Tranquil reflective water'),
                        _decoOption(ctx, gardenProv, slot, 'fountain', '⛲',
                            'Garden Fountain', 'Gentle water centerpiece'),
                        _decoOption(ctx, gardenProv, slot, 'bench', '🪑',
                            'Wooden Bench', 'Rest & reflect spot'),
                        _decoOption(ctx, gardenProv, slot, 'lantern', '🏮',
                            'Stone Lantern', 'Warm evening glow'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _decoOption(
    BuildContext ctx,
    GardenProvider prov,
    int slot,
    String type,
    String emoji,
    String title,
    String sub,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Text(emoji, style: const TextStyle(fontSize: 26)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(sub),
        trailing: ElevatedButton(
          onPressed: () async {
            await prov.addDecoration(type, slot);
            if (ctx.mounted) Navigator.pop(ctx);
          },
          child: const Text('Place'),
        ),
      ),
    );
  }

  void _showPlantSheet(BuildContext context, GardenPlantModel plant) {
    double scale = plant.scale;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(plant.emoji, style: const TextStyle(fontSize: 48)),
              const SizedBox(height: 8),
              Text(plant.displayName,
                  style: Theme.of(context).textTheme.headlineSmall),
              Text(
                '${plant.growthStageLabel} • ${plant.growthProgress}% grown',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Text('Size'),
                  Expanded(
                    child: Slider(
                      value: scale,
                      min: 0.7,
                      max: 1.4,
                      onChanged: (v) {
                        setSheetState(() => scale = v);
                        context.read<GardenProvider>().resizePlant(plant.id, v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      setState(() {
                        _movingItemId = plant.id;
                        _movingIsDecoration = false;
                      });
                    },
                    icon: const Icon(Icons.open_with_rounded, size: 18),
                    label: const Text('Move'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      context.read<GardenProvider>().waterPlant(plant.id);
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.water_drop_outlined, size: 18),
                    label: const Text('Nurture'),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      context.read<GardenProvider>().removePlant(plant.id);
                      Navigator.pop(ctx);
                    },
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Remove'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDecorationSheet(BuildContext context, GardenDecorationItem deco) {
    double scale = deco.scale;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(deco.emoji, style: const TextStyle(fontSize: 44)),
              const SizedBox(height: 6),
              Text(deco.label,
                  style: Theme.of(context).textTheme.headlineSmall),
              Row(
                children: [
                  const Text('Size'),
                  Expanded(
                    child: Slider(
                      value: scale,
                      min: 0.7,
                      max: 1.5,
                      onChanged: (v) {
                        setSheetState(() => scale = v);
                        context
                            .read<GardenProvider>()
                            .resizeDecoration(deco.id, v);
                      },
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      setState(() {
                        _movingItemId = deco.id;
                        _movingIsDecoration = true;
                      });
                    },
                    icon: const Icon(Icons.open_with_rounded, size: 18),
                    label: const Text('Move'),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      context
                          .read<GardenProvider>()
                          .removeDecoration(deco.id);
                      Navigator.pop(ctx);
                    },
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Remove'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStyleCustomizer(BuildContext context) {
    final gardenProv = context.read<GardenProvider>();
    final space = gardenProv.activeSpace;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Garden Style & Atmosphere',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text('Garden Style',
                  style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: AppConstants.gardenStyles.map((s) {
                  return ChoiceChip(
                    label: Text(s),
                    selected: space.style == s,
                    onSelected: (_) {
                      gardenProv.updateActiveSpace(style: s);
                      Navigator.pop(ctx);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text('Lighting', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: ['auto', 'day', 'sunset', 'night'].map((l) {
                  return ChoiceChip(
                    label: Text(l.toUpperCase()),
                    selected: space.lightingMode == l,
                    onSelected: (_) {
                      gardenProv.updateActiveSpace(lightingMode: l);
                      Navigator.pop(ctx);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text('Season', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: ['spring', 'summer', 'autumn', 'winter'].map((s) {
                  return ChoiceChip(
                    label: Text(s.toUpperCase()),
                    selected: space.season == s,
                    onSelected: (_) {
                      gardenProv.updateActiveSpace(season: s);
                      Navigator.pop(ctx);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Falling Petals & Leaves'),
                value: space.petalsEnabled,
                onChanged: (v) {
                  gardenProv.updateActiveSpace(petalsEnabled: v);
                  Navigator.pop(ctx);
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Evening Fireflies'),
                value: space.firefliesEnabled,
                onChanged: (v) {
                  gardenProv.updateActiveSpace(firefliesEnabled: v);
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSpaceSwitcher(BuildContext context) {
    final gardenProv = context.read<GardenProvider>();
    final nameCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Garden Spaces',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 10),
            ...gardenProv.spaces.map((s) => ListTile(
                  leading: const Icon(Icons.eco_outlined),
                  title: Text(s.name),
                  subtitle: Text(s.style),
                  trailing: s.id == gardenProv.activeSpaceId
                      ? const Icon(Icons.check_circle)
                      : null,
                  onTap: () {
                    gardenProv.selectSpace(s.id);
                    Navigator.pop(ctx);
                  },
                )),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                        hintText: 'New garden space name'),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    await gardenProv.createSpace(name: nameCtrl.text);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Create'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCollectionBook(BuildContext context, int userXp) {
    final gardenProv = context.read<GardenProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(16),
          children: [
            Text('Garden Collection Book',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Missing a habit never destroys your earned plants.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            ...PlantType.values.map((t) {
              final dummy =
                  GardenPlantModel(id: '', type: t, slotIndex: 0);
              final req = GardenPlantModel.xpRequirementFor(t);
              final unlocked = gardenProv.isPlantTypeUnlocked(t, userXp);
              final isRare = req >= 2500;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Opacity(
                    opacity: unlocked ? 1.0 : 0.35,
                    child: Text(dummy.fullEmoji,
                        style: const TextStyle(fontSize: 28)),
                  ),
                  title: Row(
                    children: [
                      Text(dummy.displayName,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      if (isRare)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text('Rare',
                              style: TextStyle(fontSize: 10)),
                        ),
                    ],
                  ),
                  subtitle: Text(unlocked
                      ? 'Unlocked'
                      : 'Unlock at $req lifetime XP'),
                  trailing: Icon(
                    unlocked ? Icons.check_circle : Icons.lock_outline,
                    color: unlocked
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _shareGarden() async {
    final ok = await ExportService.shareWidgetImage(
      _gardenCaptureKey,
      filename: 'elora_garden.png',
      text: 'Growing every day in my ELORA Virtual Garden! 🌱',
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not capture garden snapshot')),
      );
    }
  }
}

class _AmbientGardenPainter extends CustomPainter {
  final double progress;
  final bool showPetals;
  final bool showFireflies;
  final String season;

  _AmbientGardenPainter({
    required this.progress,
    required this.showPetals,
    required this.showFireflies,
    required this.season,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (showPetals) {
      final petalColor = season == 'autumn'
          ? const Color(0xFFD98245).withOpacity(0.45)
          : season == 'winter'
              ? Colors.white.withOpacity(0.65)
              : const Color(0xFFF2B5C4).withOpacity(0.45);
      final paint = Paint()..color = petalColor;
      for (int i = 0; i < 10; i++) {
        final x = ((i * 73 + progress * 90) % size.width);
        final y = ((i * 59 + progress * size.height) % size.height);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: 7, height: 4),
          paint,
        );
      }
    }
    if (showFireflies) {
      for (int i = 0; i < 8; i++) {
        final alpha = (0.3 + 0.5 * sin(progress * 2 * pi + i)).clamp(0.1, 0.9);
        final paint = Paint()
          ..color = const Color(0xFFF6E58D).withOpacity(alpha);
        final x = (size.width * ((i * 0.13 + 0.08) % 0.95));
        final y = (size.height * ((i * 0.17 + 0.12) % 0.9));
        canvas.drawCircle(Offset(x, y), 3, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientGardenPainter oldDelegate) => true;
}
