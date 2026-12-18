import 'package:flutter_test/flutter_test.dart';
import 'package:elora/models/user_model.dart';
import 'package:elora/models/habit_model.dart';
import 'package:elora/models/challenge_model.dart';
import 'package:elora/models/garden_plant_model.dart';

void main() {
  group('UserModel XP & Rank Progression', () {
    test('XP never decreases and rank progresses in exact sequence', () {
      var user = UserModel(id: 'u1', name: 'Tester');
      expect(user.rankName, 'Bronze');

      user = user.addXP(-50); // ignored
      expect(user.xp, 0);

      user = user.addXP(500);
      expect(user.rankName, 'Silver');

      user = user.addXP(1000);
      expect(user.rankName, 'Gold');

      user = user.addXP(98500);
      expect(user.xp, 100000);
      expect(user.rankName, 'Infinite Ascension');

      user = user.addXP(25000);
      expect(user.rankName, 'Infinite Ascension Tier 2');
    });
  });

  group('HabitModel Scheduling & Completion', () {
    test('Daily and Weekday scheduling works properly', () {
      final start = DateTime(2026, 1, 1);
      final weekdayHabit = HabitModel(
        id: 'h1',
        name: 'Code',
        frequency: HabitFrequency.weekdays,
        startDate: start,
      );
      // 2026-01-03 is Saturday
      expect(weekdayHabit.isScheduledForDay(DateTime(2026, 1, 2)), true);
      expect(weekdayHabit.isScheduledForDay(DateTime(2026, 1, 3)), false);

      weekdayHabit.markComplete(DateTime(2026, 1, 2), 1.0);
      expect(weekdayHabit.isCompletedOnDate(DateTime(2026, 1, 2)), true);
    });
  });

  group('ChallengeModel Progress', () {
    test('Calculates total days and completion progress accurately', () {
      final start = DateTime(2026, 3, 1);
      final end = DateTime(2026, 3, 10);
      final challenge = ChallengeModel(
        id: 'c1',
        name: '10-Day Focus',
        startDate: start,
        endDate: end,
      );
      expect(challenge.totalDays, 10);
      challenge.markComplete(start);
      expect(challenge.completedDays, 1);
      expect(challenge.progress, closeTo(0.1, 0.001));
    });
  });

  group('GardenPlantModel Growth Stages', () {
    test('Grows from Seed to Fully Grown and never regresses', () {
      final plant = GardenPlantModel(
        id: 'p1',
        type: PlantType.cherryBlossom,
        slotIndex: 0,
      );
      expect(plant.growthStage, GrowthStage.seed);
      plant.addGrowth(25);
      expect(plant.growthStage, GrowthStage.sprout);
      plant.addGrowth(25);
      expect(plant.growthStage, GrowthStage.growing);
      plant.addGrowth(25);
      expect(plant.growthStage, GrowthStage.blooming);
      plant.addGrowth(25);
      expect(plant.growthStage, GrowthStage.fullyGrown);
      plant.addGrowth(-50); // ignored
      expect(plant.growthStage, GrowthStage.fullyGrown);
    });
  });
}
