import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import '../models/accomplishment.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addAccomplishment(String userId, String description, String? notes) async {
    try {
      await _db.collection('accomplishments').add({
        'userId': userId,
        'description': description,
        'timestamp': FieldValue.serverTimestamp(),
        'notes': notes,
      });
    } catch(e) {
      print('Error adding accomplishments: $e');
      rethrow;
    }
  }

  Stream<List<Accomplishment>> getAccomplishmentsForDate(String userId, DateTime date) {
    DateTime startOfDay = DateTime(date.year, date.month, date.day, 0, 0, 0);

    DateTime endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    return _db
        .collection('accomplishments')
        .where('userId', isEqualTo: userId)
        .where('timestamp', isGreaterThanOrEqualTo: startOfDay)
        .where('timestamp', isLessThanOrEqualTo: endOfDay)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .handleError((error) {
      // ADD THIS - prints full error with link
          print('===== FIRESTORE ERROR FOR DATE =====');
          print('Full error: $error');
          print('Error toString: ${error.toString()}');
          print('====================================');
        })
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Accomplishment.fromFirestore(doc);

          }).toList();
    });
  }

  Stream<List<Accomplishment>> getAccomplishmentsForMonth(String userId, DateTime month) {
    DateTime startOfMonth = DateTime(month.year, month.month, 1);
    DateTime endOfMonth = DateTime(month.year, month.month + 1, 0, 23, 59, 59);

    return _db
        .collection('accomplishments')
        .where('userId', isEqualTo: userId)
        .where('timestamp', isGreaterThanOrEqualTo: startOfMonth)
        .where('timestamp', isLessThanOrEqualTo: endOfMonth)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Accomplishment.fromFirestore(doc);
      }).toList();
    });
  }

  Future<void> deleteAccomplishment(String accomplishmentId) async {
    try {
      await _db.collection('accomplishments').doc(accomplishmentId).delete();
    } catch (e) {
      print('Error deleting accomplishment: $e');
      rethrow;
    }

  }

  Future<void> updateAccomplishment(String accomplishmentId, String description, String? notes) async {
    try {
      await _db.collection('accomplishments').doc(accomplishmentId).update({
        'description': description,
        'notes': notes,
      });
    } catch (e) {
      print('Error updating accomplishment: $e');
      rethrow;
    }
  }
}