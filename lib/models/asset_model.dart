import 'package:cloud_firestore/cloud_firestore.dart';

class AssetModel {
  final String id;
  final String name;
  final String symbol;
  final String type; // crypto, stock, gold
  final String platform; // e.g., Ajaib, Indodax, dll
  final double totalQuantity;
  final double averageEntry;
  final double totalInvested;
  final double totalRealizedPnL;
  final double currentPrice; // Untuk Unrealized PnL nanti
  final Timestamp createdAt;
  final Timestamp updatedAt;

  AssetModel({
    required this.id,
    required this.name,
    required this.symbol,
    required this.type,
    this.platform = 'Lainnya',
    required this.totalQuantity,
    required this.averageEntry,
    required this.totalInvested,
    this.totalRealizedPnL = 0.0,
    this.currentPrice = 0.0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AssetModel.fromMap(Map<String, dynamic> data, String id) {
    return AssetModel(
      id: id,
      name: data['name'] ?? '',
      symbol: data['symbol'] ?? '',
      type: data['type'] ?? '',
      platform: data['platform'] ?? 'Lainnya',
      totalQuantity: (data['totalQuantity'] ?? 0).toDouble(),
      averageEntry: (data['averageEntry'] ?? 0).toDouble(),
      totalInvested: (data['totalInvested'] ?? 0).toDouble(),
      totalRealizedPnL: (data['totalRealizedPnL'] ?? 0).toDouble(),
      currentPrice: (data['currentPrice'] ?? 0).toDouble(),
      createdAt: data['createdAt'] as Timestamp? ?? Timestamp.now(),
      updatedAt: data['updatedAt'] as Timestamp? ?? Timestamp.now(),
    );
  }

  factory AssetModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      throw Exception('Document data is null');
    }
    return AssetModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'symbol': symbol,
      'type': type,
      'platform': platform,
      'totalQuantity': totalQuantity,
      'averageEntry': averageEntry,
      'totalInvested': totalInvested,
      'totalRealizedPnL': totalRealizedPnL,
      'currentPrice': currentPrice,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
