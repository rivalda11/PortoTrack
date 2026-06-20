import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String id;
  final String assetId;
  final String type; // buy, sell
  final double quantity;
  final double price;
  final double totalValue;
  final String exchange;
  final Timestamp date;
  final String notes;
  final Timestamp createdAt;
  final double? realizedPnL; // Null jika tipe = buy

  TransactionModel({
    required this.id,
    this.assetId = '',
    required this.type,
    required this.quantity,
    required this.price,
    required this.totalValue,
    required this.exchange,
    required this.date,
    required this.notes,
    required this.createdAt,
    this.realizedPnL,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> data, String id, [String assetId = '']) {
    return TransactionModel(
      id: id,
      assetId: assetId,
      type: data['type'] ?? '',
      quantity: (data['quantity'] ?? 0).toDouble(),
      price: (data['price'] ?? 0).toDouble(),
      totalValue: (data['totalValue'] ?? 0).toDouble(),
      exchange: data['exchange'] ?? '',
      date: data['date'] as Timestamp? ?? Timestamp.now(),
      notes: data['notes'] ?? '',
      createdAt: data['createdAt'] as Timestamp? ?? Timestamp.now(),
      realizedPnL: data['realizedPnL'] != null ? (data['realizedPnL'] as num).toDouble() : null,
    );
  }

  factory TransactionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      throw Exception('Document data is null');
    }
    final assetId = doc.reference.parent.parent?.id ?? '';
    return TransactionModel.fromMap(data, doc.id, assetId);
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'quantity': quantity,
      'price': price,
      'totalValue': totalValue,
      'exchange': exchange,
      'date': date,
      'notes': notes,
      'createdAt': createdAt,
      if (realizedPnL != null) 'realizedPnL': realizedPnL,
    };
  }
}
