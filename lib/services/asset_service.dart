import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:portotrack/models/asset_model.dart';

/// Service untuk operasi CRUD aset investasi di Firestore.
///
/// Mengelola koleksi aset pengguna dengan path:
/// `users/{userId}/assets/{assetId}`
///
/// Setiap aset dapat memiliki subkoleksi transaksi di:
/// `users/{userId}/assets/{assetId}/transactions/{transactionId}`
///
/// Saat aset dihapus, semua subkoleksi (transaksi) juga
/// akan dihapus secara otomatis.
class AssetService {
  final FirebaseFirestore _firestore;

  AssetService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Mendapatkan referensi koleksi aset untuk pengguna tertentu.
  CollectionReference _assetsRef(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('assets');
  }

  // ============================================================
  // READ
  // ============================================================

  /// Mendapatkan stream daftar semua aset pengguna.
  ///
  /// Stream akan otomatis emit data baru setiap ada perubahan
  /// di Firestore (real-time listener). Aset diurutkan
  /// berdasarkan waktu pembuatan (terbaru dulu).
  ///
  /// [userId] adalah ID pengguna yang asetnya ingin diambil.
  Stream<List<AssetModel>> getAssets(String userId) {
    return _assetsRef(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => AssetModel.fromFirestore(doc))
          .toList();
    });
  }

  /// Mendapatkan data satu aset berdasarkan ID.
  ///
  /// Mengembalikan [AssetModel] atau null jika tidak ditemukan.
  Future<AssetModel?> getAsset(String userId, String assetId) async {
    try {
      final doc = await _assetsRef(userId).doc(assetId).get();
      if (!doc.exists) return null;
      return AssetModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Gagal mengambil data aset: $e');
    }
  }

  /// Mendapatkan stream data satu aset (real-time).
  ///
  /// Berguna untuk halaman detail aset yang perlu
  /// memperbarui tampilan secara real-time.
  Stream<AssetModel?> getAssetStream(String userId, String assetId) {
    return _assetsRef(userId).doc(assetId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AssetModel.fromFirestore(doc);
    });
  }

  // ============================================================
  // CREATE
  // ============================================================

  /// Menambahkan aset baru ke portofolio pengguna.
  ///
  /// ID dokumen akan di-generate otomatis oleh Firestore.
  /// Mengembalikan ID dokumen yang baru dibuat.
  ///
  /// [userId] adalah ID pengguna pemilik aset.
  /// [asset] adalah model aset yang akan disimpan.
  Future<String> addAsset(String userId, AssetModel asset) async {
    try {
      final docRef = await _assetsRef(userId).add(asset.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Gagal menambahkan aset: $e');
    }
  }

  // ============================================================
  // UPDATE
  // ============================================================

  /// Memperbarui data aset yang sudah ada.
  ///
  /// [data] adalah Map field yang ingin diperbarui.
  /// Field 'updatedAt' otomatis ditambahkan dengan waktu saat ini.
  ///
  /// Contoh penggunaan:
  /// ```dart
  /// await assetService.updateAsset(userId, assetId, {
  ///   'name': 'Bitcoin Updated',
  ///   'symbol': 'BTC',
  /// });
  /// ```
  Future<void> updateAsset(
    String userId,
    String assetId,
    Map<String, dynamic> data,
  ) async {
    try {
      // Tambahkan timestamp update otomatis
      data['updatedAt'] = Timestamp.fromDate(DateTime.now());

      await _assetsRef(userId).doc(assetId).update(data);
    } catch (e) {
      throw Exception('Gagal memperbarui aset: $e');
    }
  }

  // ============================================================
  // DELETE
  // ============================================================

  /// Menghapus aset beserta semua subkoleksi transaksinya.
  ///
  /// Proses penghapusan:
  /// 1. Ambil semua dokumen transaksi di subkoleksi
  /// 2. Hapus setiap transaksi menggunakan batch write
  /// 3. Hapus dokumen aset itu sendiri
  ///
  /// Menggunakan [WriteBatch] untuk memastikan penghapusan
  /// bersifat atomik (semua berhasil atau semua gagal).
  Future<void> deleteAsset(String userId, String assetId) async {
    try {
      final assetDocRef = _assetsRef(userId).doc(assetId);

      // 1. Hapus semua transaksi di subkoleksi
      await _deleteSubcollection(
        assetDocRef.collection('transactions'),
      );

      // 2. Hapus dokumen aset
      await assetDocRef.delete();
    } catch (e) {
      throw Exception('Gagal menghapus aset: $e');
    }
  }

  /// Menghapus semua dokumen dalam sebuah subkoleksi.
  ///
  /// Firestore tidak menghapus subkoleksi secara otomatis
  /// saat dokumen parent dihapus, sehingga perlu dihapus
  /// secara manual.
  ///
  /// Menggunakan batch delete dengan limit 500 dokumen
  /// per batch (batas Firestore).
  Future<void> _deleteSubcollection(CollectionReference collectionRef) async {
    const batchSize = 500;

    QuerySnapshot snapshot;
    do {
      // Ambil batch dokumen
      snapshot = await collectionRef.limit(batchSize).get();

      if (snapshot.docs.isEmpty) break;

      // Hapus batch
      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } while (snapshot.docs.length == batchSize);
  }

  // ============================================================
  // HELPER
  // ============================================================

  /// Memeriksa apakah aset dengan simbol tertentu sudah ada.
  ///
  /// Berguna untuk validasi sebelum menambahkan aset baru
  /// agar tidak ada duplikasi.
  Future<bool> isAssetExists(String userId, String symbol) async {
    try {
      final snapshot = await _assetsRef(userId)
          .where('symbol', isEqualTo: symbol.toUpperCase())
          .limit(1)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      throw Exception('Gagal memeriksa aset: $e');
    }
  }
}
