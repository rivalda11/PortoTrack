import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portotrack/utils/constants.dart';
import 'package:portotrack/services/journal_service.dart';
import 'package:portotrack/models/journal_model.dart';
import 'package:portotrack/widgets/journal_card.dart';
import 'package:portotrack/screens/add_journal_screen.dart';
import 'package:portotrack/services/auth_service.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// JournalListScreen — Halaman daftar jurnal trading.
///
/// Fitur:
///   • StreamBuilder untuk daftar JournalCard realtime
///   • Setiap kartu menampilkan judul, mood, strategi, preview isi, dan tanggal
///   • Tap untuk edit jurnal (buka AddJournalScreen mode edit)
///   • Swipe to delete dengan dialog konfirmasi
///   • FAB untuk menambah jurnal baru
///   • Empty state yang informatif
///   • Mode embedded untuk digunakan di BottomNav
/// ─────────────────────────────────────────────────────────────────────────────
class JournalListScreen extends StatefulWidget {
  final bool embedded;

  const JournalListScreen({super.key, this.embedded = false});

  @override
  State<JournalListScreen> createState() => _JournalListScreenState();
}

class _JournalListScreenState extends State<JournalListScreen> {
  // ── Services ───────────────────────────────────────────────────────────────
  final JournalService _journalService = JournalService();
  final String _userId = AuthService().getCurrentUser()?.uid ?? '';

  // ── Hapus jurnal ───────────────────────────────────────────────────────────
  Future<bool> _confirmDelete(JournalModel journal) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Hapus Jurnal',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus jurnal "${journal.title}"?',
          style: GoogleFonts.poppins(
            color: Colors.white.withOpacity(0.7),
            fontSize: 14,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(color: Colors.white54),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Hapus',
              style: GoogleFonts.poppins(
                color: Colors.redAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _journalService.deleteJournal(_userId, journal.id);
        if (!mounted) return true;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Jurnal berhasil dihapus',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            backgroundColor: AppTheme.accentTeal,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
        return true;
      } catch (e) {
        if (!mounted) return false;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menghapus: ${e.toString()}',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    }
    return false;
  }

  // ── Body widget ────────────────────────────────────────────────────────────
  Widget _buildBody() {
    return StreamBuilder<List<JournalModel>>(
      stream: _journalService.getJournals(_userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppTheme.accentTeal,
              strokeWidth: 2,
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                'Terjadi kesalahan:\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: Colors.redAccent),
              ),
            ),
          );
        }

        final journals = snapshot.data ?? [];

        if (journals.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          itemCount: journals.length,
          itemBuilder: (context, index) {
            final journal = journals[index];

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Dismissible(
                key: Key(journal.id),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) => _confirmDelete(journal),
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                    size: 24,
                  ),
                ),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AddJournalScreen(existingJournal: journal),
                      ),
                    );
                  },
                  child: JournalCard(journal: journal),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_stories_outlined,
              size: 72,
              color: Colors.white.withOpacity(0.12),
            ),
            const SizedBox(height: 20),
            Text(
              'Belum ada jurnal',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white.withOpacity(0.4),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Mulai catat evaluasi trading Anda!\n'
              'Jurnal membantu Anda belajar dari\nsetiap keputusan investasi.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.white.withOpacity(0.25),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AddJournalScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(
                'Tulis Jurnal',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentTeal,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── FAB ────────────────────────────────────────────────────────────────────
  Widget _buildFAB() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.accentBlue, AppTheme.accentTeal],
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppTheme.accentTeal.withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddJournalScreen(),
            ),
          );
        },
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: const Icon(Icons.edit_rounded, size: 24),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    // Mode embedded (tab dalam BottomNav)
    if (widget.embedded) {
      return Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Text(
                  'Jurnal Trading',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Expanded(child: _buildBody()),
            ],
          ),
          Positioned(
            right: 20,
            bottom: 20,
            child: _buildFAB(),
          ),
        ],
      );
    }

    // Mode standalone
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppTheme.scaffoldBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Jurnal Trading',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddJournalScreen(),
                ),
              );
            },
            icon: Icon(
              Icons.add_rounded,
              color: AppTheme.accentTeal,
            ),
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: _buildFAB(),
    );
  }
}
