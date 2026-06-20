import 'package:cloud_firestore/cloud_firestore.dart';

class JournalModel {
  final String id;
  final String transactionId;
  final String assetId;
  final String title;
  final String content;
  final String mood; // confident, fearful, neutral
  final String strategy;
  final Timestamp createdAt;
  final Timestamp updatedAt;

  JournalModel({
    required this.id,
    required this.transactionId,
    required this.assetId,
    required this.title,
    required this.content,
    required this.mood,
    required this.strategy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory JournalModel.fromMap(Map<String, dynamic> data, String id) {
    return JournalModel(
      id: id,
      transactionId: data['transactionId'] ?? '',
      assetId: data['assetId'] ?? '',
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      mood: data['mood'] ?? '',
      strategy: data['strategy'] ?? '',
      createdAt: data['createdAt'] as Timestamp? ?? Timestamp.now(),
      updatedAt: data['updatedAt'] as Timestamp? ?? Timestamp.now(),
    );
  }

  factory JournalModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      throw Exception('Document data is null');
    }
    return JournalModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() {
    return {
      'transactionId': transactionId,
      'assetId': assetId,
      'title': title,
      'content': content,
      'mood': mood,
      'strategy': strategy,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
