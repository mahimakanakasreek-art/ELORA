import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/habit_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/tracker_provider.dart';
import '../../providers/garden_provider.dart';
import '../../providers/gamification_provider.dart';
import '../../services/export_service.dart';
import '../../services/notification_service.dart';
import '../../services/widget_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProv = context.watch<ThemeProvider>();
    final userProv = context.watch<UserProvider>();
    final authProv = context.watch<AuthProvider>();
    final user = userProv.user;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          // ── Account Settings ─────────────────────────────────────────
          _SectionTitle('Account & Cloud Sync'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline_rounded),
                  title: Text(user?.name ?? 'Explorer'),
                  subtitle: Text(
                    user?.isCloudAccount == true
                        ? '${user!.email} • ${authProv.syncStatus.message}'
                        : 'Local mode • Sign in to sync across devices',
                  ),
                  trailing: TextButton(
                    onPressed: () => context.push('/auth'),
                    child: Text(user?.isCloudAccount == true ? 'Switch' : 'Sign In'),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.sync_rounded),
                  title: const Text('Sync Progress Now'),
                  subtitle: Text(authProv.syncStatus.message),
                  onTap: () async {
                    await authProv.syncNow(
                      userProvider: userProv,
                      habitProvider: context.read<HabitProvider>(),
                      challengeProvider: context.read<ChallengeProvider>(),
                      trackerProvider: context.read<TrackerProvider>(),
                      gardenProvider: context.read<GardenProvider>(),
                      gamificationProvider:
                          context.read<GamificationProvider>(),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(authProv.syncStatus.message)),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('Change Display Name'),
                  onTap: () => _changeNameDialog(context, authProv, userProv),
                ),
                if (user?.isCloudAccount == true) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: const Text('Change Email (with verification)'),
                    onTap: () => _changeEmailDialog(context, authProv),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.lock_reset_rounded),
                    title: const Text('Reset Password'),
                    onTap: () async {
                      if (user!.email.isNotEmpty) {
                        final res = await authProv.resetPassword(user.email);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(res.success
                                  ? 'Password reset email sent to ${user.email}'
                                  : (res.error ?? 'Error')),
                            ),
                          );
                        }
                      }
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout_rounded),
                    title: const Text('Sign Out'),
                    onTap: () async {
                      await authProv.signOut(userProv);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Signed out')),
                        );
                      }
                    },
                  ),
                ],
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_forever_outlined,
                      color: Colors.red),
                  title: const Text('Delete Account',
                      style: TextStyle(color: Colors.red)),
                  onTap: () => _confirmDeleteAccount(context, authProv, userProv),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── Theme Gallery (6 Free Themes) ────────────────────────────
          _SectionTitle('Theme Gallery (All 6 Free)'),
          SizedBox(
            height: 112,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: ThemeProvider.availableThemes.length,
              itemBuilder: (_, i) {
                final name = ThemeProvider.availableThemes[i];
                final swatches = ThemeProvider.themePreviewColors[name]!;
                final selected = themeProv.currentThemeName == name;
                return GestureDetector(
                  onTap: () => themeProv.setTheme(name),
                  child: Container(
                    width: 138,
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected
                            ? colorScheme.primary
                            : colorScheme.outline.withOpacity(0.45),
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: swatches
                              .map((c) => Container(
                                    width: 18,
                                    height: 18,
                                    margin: const EdgeInsets.only(right: 4),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: c,
                                      border: Border.all(color: Colors.black12),
                                    ),
                                  ))
                              .toList(),
                        ),
                        Text(
                          name,
                          style: GoogleFonts.raleway(
                              fontSize: 13, fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          selected ? 'Active' : 'Free',
                          style: TextStyle(
                            fontSize: 11,
                            color: selected
                                ? colorScheme.primary
                                : colorScheme.onSurface.withOpacity(0.55),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          // ── Appearance ───────────────────────────────────────────────
          _SectionTitle('Appearance'),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Display Mode',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                              value: ThemeMode.light, label: Text('Light')),
                          ButtonSegment(
                              value: ThemeMode.dark, label: Text('Dark')),
                          ButtonSegment(
                              value: ThemeMode.system, label: Text('System')),
                        ],
                        selected: {themeProv.themeMode},
                        onSelectionChanged: (s) =>
                            themeProv.setThemeMode(s.first),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.color_lens_outlined),
                  title: const Text('Accent Color'),
                  trailing: CircleAvatar(
                    radius: 12,
                    backgroundColor: themeProv.accentColor,
                  ),
                  onTap: () => _pickAccentDialog(context, themeProv),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.font_download_outlined),
                  title: const Text('Font Style'),
                  subtitle: Text(themeProv.fontStyle),
                  onTap: () => _pickOption(
                    context,
                    'Font Style',
                    AppTheme.fontStyles,
                    themeProv.fontStyle,
                    themeProv.setFontStyle,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.calendar_view_month_outlined),
                  title: const Text('Calendar Appearance'),
                  subtitle: Text(themeProv.calendarStyle),
                  onTap: () => _pickOption(
                    context,
                    'Calendar Appearance',
                    ['Classic', 'Compact', 'Minimal Dots'],
                    themeProv.calendarStyle,
                    themeProv.setCalendarStyle,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── Notifications & Widgets ──────────────────────────────────
          _SectionTitle('Notifications & Android Widgets'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Enable Habit Reminders'),
                  subtitle: const Text(
                      'Permissions & daily schedule for habit/tracker reminders'),
                  onTap: () async {
                    final granted =
                        await NotificationService.requestPermissions();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(granted
                              ? 'Notifications enabled!'
                              : 'Notification permission denied'),
                        ),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.widgets_outlined),
                  title: const Text('Home-Screen Widget Appearance'),
                  subtitle: Text(themeProv.widgetAppearance),
                  onTap: () => _pickOption(
                    context,
                    'Widget Appearance',
                    ['Warm Ivory', 'Sage Calm', 'Midnight Forest', 'Minimal White'],
                    themeProv.widgetAppearance,
                    (val) async {
                      await themeProv.setWidgetAppearance(val);
                      if (context.mounted) _syncWidgetsNow(context);
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.refresh_rounded),
                  title: const Text('Refresh Android Home Widgets'),
                  subtitle: const Text(
                      'Syncs Progress, Streak, Calendar, Challenge & Tracker widgets'),
                  onTap: () => _syncWidgetsNow(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── Data, Privacy & Help ─────────────────────────────────────
          _SectionTitle('Data, Privacy & Support'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: const Text('Export My Data (JSON)'),
                  subtitle: const Text(
                      'Habits, challenges, trackers, garden & XP backup'),
                  onTap: () async {
                    final backup = {
                      'exportedAt': DateTime.now().toIso8601String(),
                      'user': userProv.user?.toJson(),
                      'habits': context
                          .read<HabitProvider>()
                          .allHabits
                          .map((h) => h.toJson())
                          .toList(),
                      'challenges': context
                          .read<ChallengeProvider>()
                          .challenges
                          .map((c) => c.toJson())
                          .toList(),
                      'trackers': context
                          .read<TrackerProvider>()
                          .trackers
                          .map((t) => t.toJson())
                          .toList(),
                      'garden': context
                          .read<GardenProvider>()
                          .allPlants
                          .map((p) => p.toJson())
                          .toList(),
                    };
                    await ExportService.shareJsonBackup(backup);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy'),
                  subtitle: const Text(
                      'Your data belongs exclusively to your account ID.'),
                  onTap: () => showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Privacy in ELORA'),
                      content: const Text(
                        'ELORA stores all habits, trackers, garden spaces, and progress locally on your device. When signed in with Firebase, data is isolated per user UID in Cloud Firestore.',
                      ),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('OK')),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.help_outline_rounded),
                  title: const Text('Help & Support'),
                  onTap: () => showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('ELORA Help'),
                      content: const Text(
                        '• Tap + on Home or Habits to create custom habits.\n'
                        '• Open Tracker Studio from Home to build 6 custom tracker types.\n'
                        '• Complete habits to earn XP and grow your Virtual Garden.\n'
                        '• Long-press your Android home screen to add the 5 ELORA widgets.',
                      ),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Got it')),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ── About ELORA ──────────────────────────────────────────────
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Image.asset(
                    AppConstants.logoPath,
                    width: 64,
                    height: 64,
                    errorBuilder: (_, __, ___) =>
                        const Text('🌿', style: TextStyle(fontSize: 40)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppConstants.appName,
                    style: GoogleFonts.raleway(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppConstants.appTagline,
                    style: GoogleFonts.lato(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Version ${AppConstants.appVersion}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _syncWidgetsNow(BuildContext context) async {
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
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Android widgets synced!')),
      );
    }
  }

  void _pickAccentDialog(BuildContext context, ThemeProvider themeProv) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pick Accent Color'),
        content: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ActionChip(
              label: const Text('Theme Default'),
              onPressed: () {
                themeProv.setAccentColor(null);
                Navigator.pop(ctx);
              },
            ),
            ...AppConstants.colorPresets.map((cVal) => GestureDetector(
                  onTap: () {
                    themeProv.setAccentColor(Color(cVal));
                    Navigator.pop(ctx);
                  },
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(cVal),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  void _pickOption(
    BuildContext context,
    String title,
    List<String> options,
    String current,
    ValueChanged<String> onSelect,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          ...options.map((opt) => ListTile(
                title: Text(opt),
                trailing: opt == current
                    ? Icon(Icons.check,
                        color: Theme.of(context).colorScheme.primary)
                    : null,
                onTap: () {
                  onSelect(opt);
                  Navigator.pop(ctx);
                },
              )),
        ],
      ),
    );
  }

  void _changeNameDialog(
      BuildContext context, AuthProvider authProv, UserProvider userProv) {
    final ctrl = TextEditingController(text: userProv.displayName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Name'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Display Name'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;
              await authProv.changeName(ctrl.text.trim(), userProv);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _changeEmailDialog(BuildContext context, AuthProvider authProv) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Email'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'New Email',
            helperText: 'A verification link will be sent before updating.',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final res =
                  await authProv.changeEmailWithVerification(ctrl.text.trim());
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(res.success
                        ? 'Verification email sent! Progress stays safe under your UID.'
                        : (res.error ?? 'Failed')),
                  ),
                );
              }
            },
            child: const Text('Send Verification'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount(
      BuildContext context, AuthProvider authProv, UserProvider userProv) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account?'),
        content: const Text(
          'This permanently deletes your account data. Local progress will be reset.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await authProv.deleteAccount(userProv);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Account deleted')),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
