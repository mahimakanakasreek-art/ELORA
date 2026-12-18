import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/habit_model.dart';
import '../models/challenge_model.dart';
import '../models/tracker_model.dart';
import '../models/garden_plant_model.dart';
import '../models/garden_space_model.dart';
import '../models/collectible_model.dart';

class SyncStatus {
  final bool synced;
  final bool isLocalOnly;
  final DateTime? lastSyncedAt;
  final String message;

  const SyncStatus({
    required this.synced,
    this.isLocalOnly = false,
    this.lastSyncedAt,
    required this.message,
  });
}

/// Offline-first Cloud Firestore sync keyed by permanent account [uid].
/// Never reduces lifetime XP or deletes unlocked collectibles/plants during merge.
class SyncService {
  static bool get isCloudAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  FirebaseFirestore? get _db =>
      isCloudAvailable ? FirebaseFirestore.instance : null;

  DocumentReference<Map<String, dynamic>>? _userDoc(String uid) =>
      _db?.collection('users').doc(uid);

  Future<SyncStatus> pushAll({
    required String uid,
    required UserModel user,
    required List<HabitModel> habits,
    required List<ChallengeModel> challenges,
    required List<TrackerModel> trackers,
    required List<GardenPlantModel> plants,
    required List<GardenSpaceModel> spaces,
    required List<CollectibleModel> collectibles,
    required Map<String, dynamic> xpLedger,
  }) async {
    if (!isCloudAvailable || _db == null || !user.isCloudAccount) {
      return const SyncStatus(
        synced: false,
        isLocalOnly: true,
        message: 'Saved locally (cloud sync requires Firebase setup).',
      );
    }

    try {
      final doc = _userDoc(uid)!;
      final batch = _db!.batch();

      batch.set(doc, {
        ...user.toJson(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      for (final h in habits) {
        batch.set(doc.collection('habits').doc(h.id), h.toJson());
      }
      for (final c in challenges) {
        batch.set(doc.collection('challenges').doc(c.id), c.toJson());
      }
      for (final t in trackers) {
        batch.set(doc.collection('trackers').doc(t.id), t.toJson());
      }
      for (final p in plants) {
        batch.set(doc.collection('garden_plants').doc(p.id), p.toJson());
      }
      for (final s in spaces) {
        batch.set(doc.collection('garden_spaces').doc(s.id), s.toJson());
      }
      for (final col in collectibles.where((e) => e.isUnlocked)) {
        batch.set(doc.collection('collectibles').doc(col.id), col.toJson());
      }
      batch.set(
        doc.collection('meta').doc('xp_ledger'),
        {'entries': xpLedger},
        SetOptions(merge: true),
      );

      await batch.commit();
      return SyncStatus(
        synced: true,
        lastSyncedAt: DateTime.now(),
        message: 'Cloud synced',
      );
    } catch (e) {
      debugPrint('Cloud push failed (offline queued or error): $e');
      return SyncStatus(
        synced: false,
        message: 'Offline mode: changes saved locally and will sync later.',
      );
    }
  }

  Future<Map<String, dynamic>?> pullUserSnapshot(String uid) async {
    if (!isCloudAvailable || _db == null) return null;
    try {
      final doc = _userDoc(uid)!;
      final userSnap = await doc.get();
      if (!userSnap.exists) return null;

      final habitsSnap = await doc.collection('habits').get();
      final challengesSnap = await doc.collection('challenges').get();
      final trackersSnap = await doc.collection('trackers').get();
      final plantsSnap = await doc.collection('garden_plants').get();
      final spacesSnap = await doc.collection('garden_spaces').get();
      final collectiblesSnap = await doc.collection('collectibles').get();
      final ledgerSnap = await doc.collection('meta').doc('xp_ledger').get();

      return {
        'user': userSnap.data(),
        'habits': habitsSnap.docs.map((d) => d.data()).toList(),
        'challenges': challengesSnap.docs.map((d) => d.data()).toList(),
        'trackers': trackersSnap.docs.map((d) => d.data()).toList(),
        'plants': plantsSnap.docs.map((d) => d.data()).toList(),
        'spaces': spacesSnap.docs.map((d) => d.data()).toList(),
        'collectibles': collectiblesSnap.docs.map((d) => d.data()).toList(),
        'xpLedger': ledgerSnap.data()?['entries'] ?? <String, dynamic>{},
      };
    } catch (e) {
      debugPrint('Cloud pull failed: $e');
      return null;
    }
  }

  Future<void> deleteUserData(String uid) async {
    if (!isCloudAvailable || _db == null) return;
    try {
      final doc = _userDoc(uid)!;
      for (final sub in [
        'habits',
        'challenges',
        'trackers',
        'garden_plants',
        'garden_spaces',
        'collectibles',
        'meta',
      ]) {
        final snap = await doc.collection(sub).get();
        for (final d in snap.docs) {
          await d.reference.delete();
        }
      }
      await doc.delete();
    } catch (e) {
      debugPrint('Cloud delete error: $e');
    }
  }
}
