import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Single entry point for local medicine storage and its Firestore copy.
class MedicineRepository {
  MedicineRepository._();

  static Box? _box;

  static Future<Box> openForUser(String uid) async {
    final boxName = 'medicines_$uid';
    if (_box?.name == boxName && _box!.isOpen) return _box!;
    _box = await Hive.openBox(boxName);
    return _box!;
  }

  static Future<void> add(String uid, Map<String, dynamic> medicine) async {
    final box = await openForUser(uid);
    final index = box.length;
    await box.add(medicine);
    await _syncToCloud(uid, medicine, index);
  }

  static Future<void> update(
    String uid,
    int index,
    Map<String, dynamic> medicine,
  ) async {
    final box = await openForUser(uid);
    await box.putAt(index, medicine);
    await _syncToCloud(uid, medicine, index);
  }

  static Future<void> delete(
    String uid,
    int index,
    Map<String, dynamic> medicine,
  ) async {
    final box = await openForUser(uid);
    await box.deleteAt(index);

    final documentId = medicine['firestoreId']?.toString();
    if (documentId == null || documentId.isEmpty) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('medicines')
          .doc(documentId)
          .delete();
    } catch (error) {
      debugPrint('Falha ao sincronizar exclusão do medicamento: $error');
    }
  }

  static Future<void> _syncToCloud(
    String uid,
    Map<String, dynamic> medicine,
    int index,
  ) async {
    try {
      final collection = FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('medicines');
      final documentId = medicine['firestoreId']?.toString();
      final reference = documentId == null || documentId.isEmpty
          ? collection.doc()
          : collection.doc(documentId);
      medicine['firestoreId'] = reference.id;
      await reference.set(medicine);
      final box = await openForUser(uid);
      if (index < box.length) await box.putAt(index, medicine);
    } catch (error) {
      // Hive remains the app's local source of truth when offline.
      debugPrint('Falha ao sincronizar medicamento com Firestore: $error');
    }
  }
}
