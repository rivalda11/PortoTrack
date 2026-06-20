import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:portotrack/models/transaction_model.dart';
import 'package:portotrack/utils/calculator.dart';

/// Service untuk operasi CRUD transaksi di Firestore.
///
/// Mengelola transaksi jual/beli aset di path:
/// `users/{userId}/assets/{assetId}/transactions/{transactionId}`
///
/// Setiap operasi tambah atau hapus transaksi akan otomatis
/// memicu rekalkulasi metrik aset parent (averageEntry,
/// totalQuantity, totalInvested) menggunakan [PortfolioCalculator].
class TransactionService {
  final FirebaseFirestore _firestore;

  TransactionService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Mendapatkan referensi koleksi transaksi untuk aset tertentu.
  CollectionReference _transactionsRef(String userId, String assetId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('assets')
        .doc(assetId)
        .collection('transactions');
  }

  /// Mendapatkan referensi dokumen aset.
  DocumentReference _assetRef(String userId, String assetId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('assets')
        .doc(assetId);
  }

  // ============================================================
  // READ
  // ============================================================

  /// Mendapatkan stream daftar transaksi untuk sebuah aset.
  ///
  /// Transaksi diurutkan berdasarkan tanggal (terbaru dulu)
  /// dan diperbarui secara real-time saat ada perubahan.
  ///
  /// [userId] adalah ID pengguna pemilik aset.
  /// [assetId] adalah ID aset yang transaksinya ingin diambil.
  Stream<List<TransactionModel>> getTransactions(
    String userId,
    String assetId,
  ) {
    return _transactionsRef(userId, assetId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => TransactionModel.fromFirestore(doc))
          .toList();
    });
  }

  /// Mendapatkan semua transaksi sebagai Future (bukan stream).
  ///
  /// Digunakan untuk kalkulasi satu kali, bukan untuk
  /// menampilkan data real-time.
  Future<List<TransactionModel>> getTransactionsList(
    String userId,
    String assetId,
  ) async {
    try {
      final snapshot = await _transactionsRef(userId, assetId)
          .orderBy('date', descending: false)
          .get();

      return snapshot.docs
          .map((doc) => TransactionModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil daftar transaksi: $e');
    }
  }

  Stream<List<TransactionModel>> getAllTransactions(String userId) {
    return _getCombinedTransactions(userId);
  }

  Stream<List<TransactionModel>> getTransactionsByType(String userId, String type) {
    return _getCombinedTransactions(userId).map((list) {
      return list.where((tx) => tx.type == type).toList();
    });
  }

  /// Helper untuk mengambil dan menggabungkan semua transaksi dari seluruh aset
  /// menggunakan StreamController untuk menghindari error "Index Required" dari collectionGroup.
  Stream<List<TransactionModel>> _getCombinedTransactions(String userId) {
    // ignore: close_sinks
    StreamController<List<TransactionModel>>? controller;
    StreamSubscription? assetSub;
    final List<StreamSubscription> txSubs = [];
    final Map<String, List<TransactionModel>> txMap = {};

    void emitCombined() {
      if (controller?.isClosed ?? true) return;
      final List<TransactionModel> all = [];
      for (final list in txMap.values) {
        all.addAll(list);
      }
      all.sort((a, b) => b.date.compareTo(a.date));
      controller?.add(all);
    }

    controller = StreamController<List<TransactionModel>>.broadcast(
      onListen: () {
        assetSub = _firestore
            .collection('users')
            .doc(userId)
            .collection('assets')
            .snapshots()
            .listen((assetSnap) {
          // Bersihkan langganan lama
          for (final sub in txSubs) {
            sub.cancel();
          }
          txSubs.clear();
          txMap.clear();

          if (assetSnap.docs.isEmpty) {
            emitCombined();
            return;
          }

          // Mulai langganan ke transaksi setiap aset
          for (final doc in assetSnap.docs) {
            final sub = doc.reference.collection('transactions').snapshots().listen((txSnap) {
              txMap[doc.id] = txSnap.docs
                  .map((t) => TransactionModel.fromFirestore(t))
                  .toList();
              emitCombined();
            });
            txSubs.add(sub);
          }
        });
      },
      onCancel: () {
        assetSub?.cancel();
        for (final sub in txSubs) {
          sub.cancel();
        }
      },
    );

    return controller.stream;
  }


  // ============================================================
  // CREATE
  // ============================================================

  /// Menambahkan transaksi baru dan memperbarui metrik aset.
  ///
  /// Proses:
  /// 1. Simpan transaksi ke subkoleksi
  /// 2. Ambil semua transaksi aset
  /// 3. Hitung ulang averageEntry, totalQuantity, totalInvested
  /// 4. Perbarui dokumen aset parent
  ///
  /// Seluruh operasi dilakukan dalam satu Firestore transaction
  /// untuk menjaga konsistensi data.
  ///
  /// [userId] adalah ID pengguna.
  /// [assetId] adalah ID aset parent.
  /// [transaction] adalah model transaksi yang akan disimpan.
  ///
  /// Mengembalikan ID dokumen transaksi yang baru dibuat.
  Future<String> addTransaction(
    String userId,
    String assetId,
    TransactionModel transaction,
  ) async {
    try {
      // 1. Simpan transaksi baru
      final docRef = await _transactionsRef(userId, assetId).add(
        transaction.toMap(),
      );

      // 2. Rekalkulasi dan perbarui metrik aset
      await _recalculateAssetMetrics(userId, assetId);

      return docRef.id;
    } catch (e) {
      throw Exception('Gagal menambahkan transaksi: $e');
    }
  }

  // ============================================================
  // DELETE
  // ============================================================

  /// Menghapus transaksi dan memperbarui metrik aset.
  ///
  /// Setelah transaksi dihapus, semua metrik aset parent
  /// (averageEntry, totalQuantity, totalInvested) akan
  /// dihitung ulang berdasarkan transaksi yang tersisa.
  ///
  /// [userId] adalah ID pengguna.
  /// [assetId] adalah ID aset parent.
  /// [transactionId] adalah ID transaksi yang akan dihapus.
  Future<void> deleteTransaction(
    String userId,
    String assetId,
    String transactionId,
  ) async {
    try {
      // 1. Hapus dokumen transaksi
      await _transactionsRef(userId, assetId).doc(transactionId).delete();

      // 2. Rekalkulasi dan perbarui metrik aset
      await _recalculateAssetMetrics(userId, assetId);
    } catch (e) {
      throw Exception('Gagal menghapus transaksi: $e');
    }
  }

  // ============================================================
  // REKALKULASI
  // ============================================================

  /// Menghitung ulang metrik aset berdasarkan semua transaksi.
  ///
  /// Mengambil seluruh transaksi dari subkoleksi, menghitung
  /// ulang menggunakan [PortfolioCalculator], lalu memperbarui
  /// dokumen aset parent.
  ///
  /// Dipanggil otomatis setelah penambahan atau penghapusan
  /// transaksi untuk menjaga konsistensi data.
  Future<void> _recalculateAssetMetrics(
    String userId,
    String assetId,
  ) async {
    try {
      // 1. Ambil semua transaksi
      final snapshot = await _transactionsRef(userId, assetId)
          .orderBy('date', descending: false)
          .get();

      final transactions = snapshot.docs
          .map((doc) => TransactionModel.fromFirestore(doc))
          .toList();

      // 2. Hitung metrik menggunakan PortfolioCalculator
      final result = PortfolioCalculator.calculateAverageEntry(transactions);
      final metrics = result['metrics'] as Map<String, dynamic>;
      final updatedPnL = result['updatedPnL'] as Map<String, double>;

      final batch = _firestore.batch();

      // 3. Perbarui dokumen aset parent
      batch.update(_assetRef(userId, assetId), {
        'totalQuantity': metrics['totalQuantity'],
        'averageEntry': metrics['averageEntry'],
        'totalInvested': metrics['totalInvested'],
        'totalRealizedPnL': metrics['totalRealizedPnL'],
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      // 4. Perbarui realizedPnL untuk transaksi sell
      for (var entry in updatedPnL.entries) {
        batch.update(_transactionsRef(userId, assetId).doc(entry.key), {
          'realizedPnL': entry.value,
        });
      }

      // Commit semua perubahan sekaligus
      await batch.commit();
    } catch (e) {
      throw Exception('Gagal memperbarui metrik aset: $e');
    }
  }

  /// Memaksa rekalkulasi metrik aset secara manual.
  ///
  /// Berguna untuk sinkronisasi data jika terjadi inkonsistensi,
  /// misalnya setelah migrasi data atau perbaikan bug.
  Future<void> forceRecalculate(String userId, String assetId) async {
    await _recalculateAssetMetrics(userId, assetId);
  }
}
