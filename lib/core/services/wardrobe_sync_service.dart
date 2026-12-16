import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../presentation/controllers/outfits_controller.dart';
import '../../presentation/controllers/wardrobe_controller.dart';
import 'firebase_service.dart';

class WardrobeSyncService {
  static bool get _isFirebaseReady =>
      Get.isRegistered<FirebaseService>() && FirebaseService.to.isFirebaseInitialized;

  static FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  static FirebaseStorage get _storage => FirebaseStorage.instance;
  static FirebaseAuth get _auth => FirebaseAuth.instance;

  /// Returns current user ID if Firebase is ready and user is logged in
  static String? get _currentUserId {
    if (!_isFirebaseReady) return null;
    return _auth.currentUser?.uid;
  }

  /// Syncs a single item to Firebase Cloud (Firestore + Storage)
  static Future<void> syncItemToCloud(ClothingItem item) async {
    final uid = _currentUserId;
    if (uid == null) {
      debugPrint('[WardrobeSync] User not logged in, keeping item local-only.');
      return;
    }

    try {
      String? cloudImageUrl = item.cloudImageUrl;

      // Upload local image to Firebase Storage if not already uploaded
      if (item.imagePath != null &&
          item.imagePath!.isNotEmpty &&
          File(item.imagePath!).existsSync() &&
          (cloudImageUrl == null || cloudImageUrl.isEmpty)) {
        final file = File(item.imagePath!);
        final storageRef = _storage.ref().child('users/$uid/wardrobe/${item.id}.png');
        final uploadTask = await storageRef.putFile(
          file,
          SettableMetadata(contentType: 'image/png'),
        );
        cloudImageUrl = await uploadTask.ref.getDownloadURL();
      }

      // Save metadata to Cloud Firestore
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('wardrobe')
          .doc(item.id)
          .set({
        'id': item.id,
        'name': item.name,
        'category': item.category.name,
        'localImagePath': item.imagePath,
        'cloudImageUrl': cloudImageUrl,
        'colorTag': item.colorTag,
        'brand': item.brand,
        'addedAt': Timestamp.fromDate(item.addedAt),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint('[WardrobeSync] Item ${item.id} (${item.name}) synced to Firebase.');
    } catch (e) {
      debugPrint('[WardrobeSync] Cloud sync notice: $e (Item remains safely in local storage)');
    }
  }

  /// Deletes an item from Firebase
  static Future<void> deleteItemFromCloud(String itemId) async {
    final uid = _currentUserId;
    if (uid == null) return;

    try {
      // Delete document from Firestore
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('wardrobe')
          .doc(itemId)
          .delete();

      // Delete image from Storage if exists
      try {
        final storageRef = _storage.ref().child('users/$uid/wardrobe/$itemId.png');
        await storageRef.delete();
      } catch (_) {}

      debugPrint('[WardrobeSync] Item $itemId deleted from Firebase.');
    } catch (e) {
      debugPrint('[WardrobeSync] Cloud delete notice: $e');
    }
  }

  /// Pulls all wardrobe items from Firestore for the logged-in user
  static Future<List<ClothingItem>> fetchItemsFromCloud() async {
    final uid = _currentUserId;
    if (uid == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('wardrobe')
          .orderBy('addedAt', descending: true)
          .get();

      final cloudItems = <ClothingItem>[];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final timestamp = data['addedAt'] as Timestamp?;
        final addedDate = timestamp?.toDate() ?? DateTime.now();

        cloudItems.add(ClothingItem(
          id: data['id'] as String? ?? doc.id,
          name: data['name'] as String? ?? '',
          category: ClothingCategory.values.firstWhere(
            (c) => c.name == data['category'],
            orElse: () => ClothingCategory.tops,
          ),
          imagePath: data['localImagePath'] as String?,
          cloudImageUrl: data['cloudImageUrl'] as String?,
          colorTag: data['colorTag'] as String? ?? '#808080',
          brand: data['brand'] as String? ?? '',
          addedAt: addedDate,
        ));
      }
      return cloudItems;
    } catch (e) {
      debugPrint('[WardrobeSync] Could not fetch from cloud: $e');
      return [];
    }
  }

  // ─── Outfits Cloud Sync ────────────────────────────────────────────────────
  static Future<void> syncOutfitToCloud(OutfitModel outfit) async {
    final uid = _currentUserId;
    if (uid == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('outfits')
          .doc(outfit.id)
          .set({
        ...outfit.toJson(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('[WardrobeSync] Outfit sync notice: $e');
    }
  }

  static Future<void> deleteOutfitFromCloud(String outfitId) async {
    final uid = _currentUserId;
    if (uid == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('outfits')
          .doc(outfitId)
          .delete();
    } catch (e) {
      debugPrint('[WardrobeSync] Outfit delete notice: $e');
    }
  }

  static Future<List<OutfitModel>> fetchOutfitsFromCloud() async {
    final uid = _currentUserId;
    if (uid == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('outfits')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => OutfitModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      debugPrint('[WardrobeSync] Could not fetch outfits from cloud: $e');
      return [];
    }
  }

  // ─── Calendar Plans Cloud Sync ─────────────────────────────────────────────
  static Future<void> syncCalendarPlanToCloud(CalendarOutfitModel plan) async {
    final uid = _currentUserId;
    if (uid == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('calendar_plans')
          .doc(plan.dateKey)
          .set({
        ...plan.toJson(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('[WardrobeSync] Calendar sync notice: $e');
    }
  }

  static Future<void> deleteCalendarPlanFromCloud(String dateKey) async {
    final uid = _currentUserId;
    if (uid == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('calendar_plans')
          .doc(dateKey)
          .delete();
    } catch (e) {
      debugPrint('[WardrobeSync] Calendar delete notice: $e');
    }
  }

  static Future<Map<String, CalendarOutfitModel>> fetchCalendarPlansFromCloud() async {
    final uid = _currentUserId;
    if (uid == null) return {};

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('calendar_plans')
          .get();

      final plans = <String, CalendarOutfitModel>{};
      for (final doc in snapshot.docs) {
        final plan = CalendarOutfitModel.fromJson({...doc.data(), 'dateKey': doc.id});
        plans[plan.dateKey] = plan;
      }
      return plans;
    } catch (e) {
      debugPrint('[WardrobeSync] Could not fetch calendar plans from cloud: $e');
      return {};
    }
  }
}
