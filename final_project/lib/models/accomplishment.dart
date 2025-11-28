import 'package:cloud_firestore/cloud_firestore.dart';

class Accomplishment {
  String id;

  String userId;

  String description;

  DateTime timestamp;

  String? notes;

  Accomplishment({
    required this.id,
    required this.userId,
    required this.description,
    required this.timestamp,
    this.notes
  });

  factory Accomplishment.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;

    return Accomplishment(
        id: doc.id,
        userId: data['userId'],
        description: data['description'],
        timestamp: (data['timestamp'] as Timestamp).toDate(),
        notes: data['notes']
    );

  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'description': description,
      'timestamp': Timestamp.fromDate(timestamp),
      'notes': notes
    };
  }



}

