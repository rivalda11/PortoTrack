import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portotrack/models/transaction_model.dart';
import 'package:portotrack/utils/calculator.dart';
import 'package:portotrack/utils/constants.dart';

/// Widget kartu transaksi untuk menampilkan detail jual/beli.
///
/// Fitur:
/// - Ikon arah transaksi (hijau atas untuk beli, merah bawah untuk jual)
/// - Informasi exchange dan tanggal transaksi
/// - Detail kuantitas, harga per unit, dan total nilai
/// - Swipe ke kiri untuk menghapus (Dismissible)
///
/// Contoh penggunaan:
/// ```dart
/// TransactionCard(
///   transaction: transactionModel,
///   assetName: 'Bitcoin',
///   onDelete: () => _deleteTransaction(transactionModel.id),
/// )
/// ```
class TransactionCard extends StatelessWidget {
  /// Model data transaksi yang akan ditampilkan
  final TransactionModel transaction;

  /// Nama aset terkait (opsional, untuk tampilan konteks)
  final String? assetName;

  /// Callback saat transaksi dihapus via swipe
  final VoidCallback? onDelete;

  /// Callback saat kartu ditekan
  final VoidCallback? onTap;

  const TransactionCard({
    super.key,
    required this.transaction,
    this.assetName,
    this.onDelete,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Apakah transaksi pembelian
    final isBuy = transaction.type == 'buy';

    // Warna berdasarkan jenis transaksi
    final typeColor = isBuy ? AppConstants.profitGreen : AppConstants.lossRed;

    // Widget kartu utama
    final cardWidget = GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppConstants.cardBg,
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          border: Border.all(color: AppConstants.borderColor, width: 1),
        ),
        child: Row(
          children: [
            // Ikon jenis transaksi
            _buildTypeIcon(isBuy, typeColor),
            const SizedBox(width: 14),

            // Informasi utama
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Baris 1: Jenis transaksi + Nama aset
                  Row(
                    children: [
                      // Badge jenis transaksi
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: typeColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isBuy ? 'BELI' : 'JUAL',
                          style: GoogleFonts.poppins(
                            color: typeColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),

                      // Badge PnL
                      if (!isBuy && transaction.realizedPnL != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: (transaction.realizedPnL! >= 0 ? AppConstants.profitGreen : AppConstants.lossRed).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            transaction.realizedPnL! >= 0 
                                ? 'Untung: ${_formatCurrency(transaction.realizedPnL!)}' 
                                : 'Rugi: ${_formatCurrency(transaction.realizedPnL!.abs())}',
                            style: GoogleFonts.poppins(
                              color: transaction.realizedPnL! >= 0 ? AppConstants.profitGreen : AppConstants.lossRed,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],

                      // Nama aset (jika disediakan)
                      if (assetName != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            assetName!,
                            style: GoogleFonts.poppins(
                              color: AppConstants.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Baris 2: Exchange dan tanggal
                  Row(
                    children: [
                      // Exchange
                      if (transaction.exchange.isNotEmpty) ...[
                        Icon(
                          Icons.account_balance_outlined,
                          color: AppConstants.textHint,
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          transaction.exchange,
                          style: GoogleFonts.poppins(
                            color: AppConstants.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],

                      // Tanggal
                      Icon(
                        Icons.calendar_today_outlined,
                        color: AppConstants.textHint,
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatDate(transaction.date.toDate()),
                        style: GoogleFonts.poppins(
                          color: AppConstants.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Detail finansial
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Kuantitas
                Text(
                  '${_formatQuantity(transaction.quantity)} unit',
                  style: GoogleFonts.poppins(
                    color: AppConstants.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),

                // Harga per unit
                Text(
                  '@ ${_formatCurrency(transaction.price)}',
                  style: GoogleFonts.poppins(
                    color: AppConstants.textHint,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 4),

                // Total nilai transaksi
                Text(
                  _formatCurrency(transaction.totalValue),
                  style: GoogleFonts.poppins(
                    color: typeColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    // Bungkus dengan Dismissible jika onDelete disediakan
    if (onDelete != null) {
      return Dismissible(
        key: Key(transaction.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onDelete?.call(),
        confirmDismiss: (_) => _showDeleteConfirmation(context),
        background: _buildDeleteBackground(),
        child: cardWidget,
      );
    }

    return cardWidget;
  }

  /// Membangun ikon lingkaran berdasarkan jenis transaksi.
  ///
  /// Beli: panah hijau ke atas (menandakan masuk)
  /// Jual: panah merah ke bawah (menandakan keluar)
  Widget _buildTypeIcon(bool isBuy, Color color) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        isBuy ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
        color: color,
        size: 22,
      ),
    );
  }

  /// Membangun latar belakang merah untuk aksi swipe hapus.
  Widget _buildDeleteBackground() {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
      decoration: BoxDecoration(
        color: AppConstants.lossRed.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.delete_outline_rounded,
            color: AppConstants.lossRed,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            'Hapus',
            style: GoogleFonts.poppins(
              color: AppConstants.lossRed,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Menampilkan dialog konfirmasi sebelum menghapus transaksi.
  Future<bool> _showDeleteConfirmation(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppConstants.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Hapus Transaksi',
          style: GoogleFonts.poppins(
            color: AppConstants.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus transaksi ini? '
          'Tindakan ini tidak dapat dibatalkan dan akan '
          'memperbarui kalkulasi portofolio Anda.',
          style: GoogleFonts.poppins(
            color: AppConstants.textSecondary,
            fontSize: 13,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(
                color: AppConstants.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Hapus',
              style: GoogleFonts.poppins(
                color: AppConstants.lossRed,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Memformat DateTime ke string tanggal yang mudah dibaca.
  ///
  /// Format: "DD MMM YYYY" (contoh: "15 Jun 2026")
  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatQuantity(double quantity) {
    if (quantity == quantity.roundToDouble()) {
      return quantity.toInt().toString();
    }
    return quantity.toStringAsFixed(4).replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  String _formatCurrency(double amount) {
    return 'Rp ${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }
}
