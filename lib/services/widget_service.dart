import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import '../models/habit_model.dart';
import '../models/challenge_model.dart';
import '../models/tracker_model.dart';

/// Bridges ELORA Flutter state to real native Android Home-Screen AppWidgets.
class WidgetService {
  WidgetService._();

  static const String androidProgressProvider = 'EloraProgressWidgetProvider';
  static const String androidStreakProvider = 'EloraStreakWidgetProvider';
  static const String androidCalendarProvider = 'EloraCalendarWidgetProvider';
  static const String androidChallengeProvider = 'EloraChallengeWidgetProvider';
  static const String androidTrackerProvider = 'EloraTrackerWidgetProvider';

  static Future<void> syncAllWidgets({
    required List<HabitModel> todaysHabits,
    required double completionRate,
    required int bestStreak,
    required int xp,
    required String rankName,
    ChallengeModel? activeChallenge,
    TrackerModel? selectedTracker,
    String widgetAppearance = 'Warm Ivory',
    Map<String, double>? weekRates,
  }) async {
    try {
      final completedCount =
          todaysHabits.where((h) => h.isCompletedToday).length;
      final totalCount = todaysHabits.length;
      final pct = (completionRate * 100).round();

      await HomeWidget.saveWidgetData<String>(
          'widget_appearance', widgetAppearance);
      await HomeWidget.saveWidgetData<int>('daily_completed', completedCount);
      await HomeWidget.saveWidgetData<int>('daily_total', totalCount);
      await HomeWidget.saveWidgetData<int>('daily_percent', pct);
      await HomeWidget.saveWidgetData<int>('best_streak', bestStreak);
      await HomeWidget.saveWidgetData<int>('user_xp', xp);
      await HomeWidget.saveWidgetData<String>('user_rank', rankName);

      if (activeChallenge != null) {
        await HomeWidget.saveWidgetData<String>(
            'challenge_name', activeChallenge.name);
        await HomeWidget.saveWidgetData<int>(
            'challenge_percent', (activeChallenge.progress * 100).round());
        await HomeWidget.saveWidgetData<int>(
            'challenge_days_left', activeChallenge.remainingDays);
        await HomeWidget.saveWidgetData<String>(
            'challenge_emoji', activeChallenge.emoji);
      } else {
        await HomeWidget.saveWidgetData<String>(
            'challenge_name', 'No Active Challenge');
        await HomeWidget.saveWidgetData<int>('challenge_percent', 0);
        await HomeWidget.saveWidgetData<int>('challenge_days_left', 0);
        await HomeWidget.saveWidgetData<String>('challenge_emoji', '🎯');
      }

      if (selectedTracker != null) {
        final todayVal = selectedTracker.getEntry(DateTime.now()) ?? 'Not logged';
        await HomeWidget.saveWidgetData<String>(
            'tracker_name', selectedTracker.name);
        await HomeWidget.saveWidgetData<String>(
            'tracker_emoji', selectedTracker.emoji);
        await HomeWidget.saveWidgetData<String>('tracker_today', todayVal);
      } else {
        await HomeWidget.saveWidgetData<String>(
            'tracker_name', 'Custom Tracker');
        await HomeWidget.saveWidgetData<String>('tracker_emoji', '📊');
        await HomeWidget.saveWidgetData<String>(
            'tracker_today', 'Tap to log today');
      }

      if (weekRates != null) {
        await HomeWidget.saveWidgetData<String>(
            'calendar_week_json', jsonEncode(weekRates));
      }

      for (final provider in [
        androidProgressProvider,
        androidStreakProvider,
        androidCalendarProvider,
        androidChallengeProvider,
        androidTrackerProvider,
      ]) {
        await HomeWidget.updateWidget(androidName: provider);
      }
    } catch (e) {
      debugPrint('WidgetService sync skipped (non-Android or not configured): $e');
    }
  }
}
