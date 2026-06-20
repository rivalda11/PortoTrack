import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portotrack/utils/constants.dart';
import 'package:portotrack/services/transaction_service.dart';
import 'package:portotrack/models/transaction_model.dart';
import 'package:portotrack/widgets/transaction_card.dart';
import 'package:portotrack/services/auth_service.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// TransactionListScreen — Halaman riwayat semua transaksi.
///
/// Fitur:
///   • Filter chip: Semua, Beli, Jual
///   • StreamBuilder untuk daftar TransactionCard realtime
///   • Swipe to delete dengan dialog konfirmasi
///   • Empty state yang informatif
///   • Mode embedded (tanpa AppBar) untuk digunakan di BottomNav
/// ─────────────────────────────────────────────────────────────────────────────
class TransactionListScreen extends StatefulWidget {
  /// Jika true, layar ditampilkan tanpa AppBar (untuk embedded di tab).
  final bool embedded;

  const TransactionListScreen({super.key, this.embedded = false});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  final TransactionService _transactionService = TransactionService();
  final String _userId = AuthService().getCurrentUser()?.uid ?? '';

  // ── State ──────────────────────────────────────────────────────────────────
  String _selectedFilter = 'Semua';
  final List<String> _filters = ['Semua', 'Beli', 'Jual'];

  // ── Hapus transaksi ────────────────────────────────────────────────────────
  Future<bool> _confirmDelete(TransactionModel transaction) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Hapus Transaksi',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          '${transaction.type == 'buy' ? 'pembelian' : 'penjualan'} ini?',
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
        await _transactionService.deleteTransaction(_userId, transaction.assetId, transaction.id);
        if (!mounted) return true;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Transaksi berhasil dihapus',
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

  // ── Filter stream ──────────────────────────────────────────────────────────
  Stream<List<TransactionModel>> _getFilteredStream() {
    switch (_selectedFilter) {
      case 'Beli':
        return _transactionService.getTransactionsByType(_userId, 'buy');
      case 'Jual':
        return _transactionService.getTransactionsByType(_userId, 'sell');
      default:
        return _transactionService.getAllTransactions(_userId);
    }
  }

  // ── UI ─────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final body = Column(
      children: [
        // ── Filter chips ───────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Row(
            children: _filters.map((filter) {
              final isSelected = _selectedFilter == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedFilter = filter),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.accentTeal.withOpacity(0.2)
                          : AppTheme.cardBg,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.accentTeal
                            : Colors.white.withOpacity(0.08),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      filter,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected
                            ? AppTheme.accentTeal
                            : Colors.white.withOpacity(0.5),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        // ── List transaksi ─────────────────────────────────────────────
        Expanded(
          child: StreamBuilder<List<TransactionModel>>(
            stream: _getFilteredStream(),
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

              final transactions = snapshot.data ?? [];

              if (transactions.isEmpty) {
                return _buildEmptyState();
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final tx = transactions[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Dismissible(
                      key: Key(tx.id),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) => _confirmDelete(tx),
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
                      child: TransactionCard(transaction: tx),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );

    // Jika mode embedded (di dalam BottomNav), tampilkan tanpa Scaffold sendiri
    if (widget.embedded) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Text(
              'Riwayat Transaksi',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          Expanded(child: body),
        ],
      );
    }

    // Mode standalone (push screen)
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
          'Riwayat Transaksi',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: body,
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 72,
            color: Colors.white.withOpacity(0.12),
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada transaksi',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.4),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Transaksi yang Anda catat akan\nmuncul di sini',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.white.withOpacity(0.25),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
