import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:portotrack/models/journal_model.dart';

/// Service untuk operasi CRUD jurnal trading di Firestore.
///
/// Mengelola koleksi jurnal pengguna di path:
/// `users/{userId}/journals/{journalId}`
///
/// Jurnal dapat difilter berdasarkan aset tertentu
/// menggunakan field 'assetId'.
class JournalService {
  final FirebaseFirestore _firestore;

  JournalService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Mendapatkan referensi koleksi jurnal untuk pengguna tertentu.
  CollectionReference _journalsRef(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('journals');
  }

  // ============================================================
  // READ
  // ============================================================

  /// Mendapatkan stream semua jurnal pengguna.
  ///
  /// Jurnal diurutkan berdasarkan waktu pembuatan (terbaru dulu)
  /// dan diperbarui secara real-time.
  ///
  /// [userId] adalah ID pengguna yang jurnalnya ingin diambil.
  Stream<List<JournalModel>> getJournals(String userId) {
    return _journalsRef(userId)
        .snapshots()
        .map((snapshot) {
      final journals = snapshot.docs
          .map((doc) => JournalModel.fromFirestore(doc))
          .toList();
      // Sort lokal berdasarkan waktu (terbaru dulu)
      journals.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return journals;
    });
  }

  /// Mendapatkan stream jurnal yang terkait dengan aset tertentu.
  ///
  /// Filter berdasarkan field 'assetId' di dokumen jurnal.
  /// Diurutkan berdasarkan waktu pembuatan (terbaru dulu).
  ///
  /// [userId] adalah ID pengguna.
  /// [assetId] adalah ID aset yang jurnalnya ingin difilter.
  Stream<List<JournalModel>> getJournalsByAsset(
    String userId,
    String assetId,
  ) {
    return _journalsRef(userId)
        .where('assetId', isEqualTo: assetId)
        .snapshots()
        .map((snapshot) {
      final journals = snapshot.docs
          .map((doc) => JournalModel.fromFirestore(doc))
          .toList();
      // Sort lokal berdasarkan waktu (terbaru dulu)
      journals.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return journals;
    });
  }

  /// Mendapatkan satu jurnal berdasarkan ID.
  ///
  /// Mengembalikan [JournalModel] atau null jika tidak ditemukan.
  Future<JournalModel?> getJournal(String userId, String journalId) async {
    try {
      final doc = await _journalsRef(userId).doc(journalId).get();
      if (!doc.exists) return null;
      return JournalModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Gagal mengambil data jurnal: $e');
    }
  }

  // ============================================================
  // CREATE
  // ============================================================

  /// Menambahkan jurnal trading baru.
  ///
  /// ID dokumen akan di-generate otomatis oleh Firestore.
  /// Mengembalikan ID dokumen yang baru dibuat.
  ///
  /// [userId] adalah ID pengguna pemilik jurnal.
  /// [journal] adalah model jurnal yang akan disimpan.
  Future<String> addJournal(String userId, JournalModel journal) async {
    try {
      final docRef = await _journalsRef(userId).add(journal.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Gagal menambahkan jurnal: $e');
    }
  }

  // ============================================================
  // UPDATE
  // ============================================================

  /// Memperbarui data jurnal yang sudah ada.
  ///
  /// [data] adalah Map field yang ingin diperbarui.
  /// Field 'updatedAt' otomatis ditambahkan dengan waktu saat ini.
  ///
  /// Contoh penggunaan:
  /// ```dart
  /// await journalService.updateJournal(userId, journalId, {
  ///   'title': 'Judul Baru',
  ///   'content': 'Konten yang diperbarui',
  ///   'mood': 'confident',
  /// });
  /// ```
  Future<void> updateJournal(
    String userId,
    String journalId,
    Map<String, dynamic> data,
  ) async {
    try {
      // Tambahkan timestamp update otomatis
      data['updatedAt'] = Timestamp.fromDate(DateTime.now());

      await _journalsRef(userId).doc(journalId).update(data);
    } catch (e) {
      throw Exception('Gagal memperbarui jurnal: $e');
    }
  }

  // ============================================================
  // DELETE
  // ============================================================

  /// Menghapus jurnal berdasarkan ID.
  ///
  /// [userId] adalah ID pengguna pemilik jurnal.
  /// [journalId] adalah ID jurnal yang akan dihapus.
  Future<void> deleteJournal(String userId, String journalId) async {
    try {
      await _journalsRef(userId).doc(journalId).delete();
    } catch (e) {
      throw Exception('Gagal menghapus jurnal: $e');
    }
  }

  /// Menghapus semua jurnal yang terkait dengan aset tertentu.
  ///
  /// Berguna saat menghapus aset, agar jurnal terkait
  /// juga ikut dihapus. Menggunakan batch delete
  /// untuk efisiensi.
  Future<void> deleteJournalsByAsset(String userId, String assetId) async {
    try {
      final snapshot = await _journalsRef(userId)
          .where('assetId', isEqualTo: assetId)
          .get();

      if (snapshot.docs.isEmpty) return;

      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw Exception('Gagal menghapus jurnal aset: $e');
    }
  }

  // ============================================================
  // HELPER
  // ============================================================

  /// Mendapatkan jumlah total jurnal pengguna.
  ///
  /// Berguna untuk menampilkan statistik di dashboard.
  Future<int> getJournalCount(String userId) async {
    try {
      final snapshot = await _journalsRef(userId).count().get();
      return snapshot.count ?? 0;
    } catch (e) {
      throw Exception('Gagal menghitung jumlah jurnal: $e');
    }
  }
}
