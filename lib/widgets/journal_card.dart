import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portotrack/models/journal_model.dart';
import 'package:portotrack/utils/constants.dart';

/// Widget kartu jurnal trading untuk ditampilkan di daftar.
///
/// Menampilkan informasi ringkas jurnal termasuk:
/// - Judul jurnal dan tanggal pembuatan
/// - Badge mood (emoji + warna) berdasarkan sentimen
/// - Chip strategi trading yang digunakan
/// - Preview konten yang dipotong (truncated)
///
/// Mendukung callback [onTap] untuk navigasi ke detail jurnal.
///
/// Contoh penggunaan:
/// ```dart
/// JournalCard(
///   journal: journalModel,
///   onTap: () => Navigator.push(context, ...),
/// )
/// ```
class JournalCard extends StatelessWidget {
  /// Model data jurnal yang akan ditampilkan
  final JournalModel journal;

  /// Callback saat kartu ditekan
  final VoidCallback? onTap;

  const JournalCard({
    super.key,
    required this.journal,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppConstants.cardBg,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: _getMoodColor(), width: 2),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          journal.title.isNotEmpty ? journal.title : '(Tanpa Judul)',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              journal.content.isNotEmpty ? journal.content : '(Isi jurnal kosong)',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${_getMoodEmoji()} ${_getMoodLabel()}',
                  style: TextStyle(color: _getMoodColor(), fontSize: 12, fontWeight: FontWeight.bold),
                ),
                if (journal.strategy.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  const Text('|', style: TextStyle(color: Colors.white38)),
                  const SizedBox(width: 8),
                  Text(
                    journal.strategy,
                    style: const TextStyle(color: AppConstants.accentBlue, fontSize: 12),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _formatDate(journal.createdAt.toDate()),
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        ),
        trailing: const Icon(Icons.edit_note_rounded, color: Colors.white54),
      ),
    );
  }

  /// Mendapatkan warna berdasarkan mood jurnal.
  Color _getMoodColor() {
    switch (journal.mood) {
      case 'confident':
        return AppConstants.profitGreen;
      case 'fearful':
        return AppConstants.lossRed;
      default:
        return AppConstants.accentBlue;
    }
  }

  String _getMoodEmoji() {
    switch (journal.mood) {
      case 'confident': return '🚀';
      case 'fearful': return '😨';
      default: return '😐';
    }
  }

  String _getMoodLabel() {
    switch (journal.mood) {
      case 'confident': return 'Percaya Diri';
      case 'fearful': return 'Takut';
      default: return 'Netral';
    }
  }

  /// Memformat DateTime ke string tanggal yang mudah dibaca.
  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${months[date.month - 1]} ${date.year}, $hour:$minute';
  }
}
