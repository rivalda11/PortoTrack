import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:portotrack/models/asset_model.dart';
import 'package:portotrack/services/asset_service.dart';
import 'package:portotrack/services/auth_service.dart';
import 'package:portotrack/services/transaction_service.dart';
import 'package:portotrack/screens/add_transaction_screen.dart';
import 'package:portotrack/widgets/transaction_card.dart';
import 'package:portotrack/utils/constants.dart';
import 'package:portotrack/models/transaction_model.dart';

class AssetDetailScreen extends StatefulWidget {
  final AssetModel asset;

  const AssetDetailScreen({super.key, required this.asset});

  @override
  State<AssetDetailScreen> createState() => _AssetDetailScreenState();
}

class _AssetDetailScreenState extends State<AssetDetailScreen> {
  final AssetService _assetService = AssetService();
  final TransactionService _transactionService = TransactionService();
  final String _userId = AuthService().getCurrentUser()?.uid ?? '';

  void _deleteAsset() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        title: Text('Hapus Aset', style: GoogleFonts.poppins(color: Colors.white)),
        content: Text(
          'Yakin ingin menghapus ${widget.asset.name}? Semua riwayat transaksi untuk aset ini juga akan dihapus.',
          style: GoogleFonts.poppins(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal', style: GoogleFonts.poppins(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Hapus', style: GoogleFonts.poppins(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _assetService.deleteAsset(_userId, widget.asset.id);
      if (mounted) Navigator.pop(context);
    }
  }

  IconData _getIcon() {
    switch (widget.asset.type) {
      case 'Cryptocurrency':
        return Icons.currency_bitcoin;
      case 'Saham':
        return Icons.business;
      case 'Emas Digital':
        return Icons.diamond;
      default:
        return Icons.account_balance_wallet;
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Detail Aset', style: GoogleFonts.poppins(color: Colors.white)),
      ),
      body: StreamBuilder<AssetModel?>(
        stream: _assetService.getAssetStream(_userId, widget.asset.id),
        builder: (context, snapshot) {
          final asset = snapshot.data ?? widget.asset;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppTheme.cardBg,
                      child: Icon(_getIcon(), color: AppTheme.accentTeal, size: 30),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${asset.name} (${asset.symbol})',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.accentTeal.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            asset.type,
                            style: GoogleFonts.poppins(color: AppTheme.accentTeal, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(child: _buildMetricCard('Total Kepemilikan', '${asset.totalQuantity} unit')),
                    const SizedBox(width: 16),
                    Expanded(child: _buildMetricCard('Avg Entry', formatter.format(asset.averageEntry))),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildMetricCard('Total Investasi', formatter.format(asset.totalInvested))),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildMetricCard(
                        'Total PnL',
                        asset.totalRealizedPnL == 0 
                            ? 'Rp 0' 
                            : (asset.totalRealizedPnL > 0 
                                ? '+ ${formatter.format(asset.totalRealizedPnL)}' 
                                : '- ${formatter.format(asset.totalRealizedPnL.abs())}'),
                        valueColor: asset.totalRealizedPnL > 0 
                            ? AppConstants.profitGreen 
                            : (asset.totalRealizedPnL < 0 ? AppConstants.lossRed : Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.accentTeal.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.accentTeal),
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => AddTransactionScreen(initialAsset: asset, isSell: false)),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                          ),
                          child: Text('+ Beli', style: GoogleFonts.poppins(color: AppTheme.accentTeal, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.redAccent),
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => AddTransactionScreen(initialAsset: asset, isSell: true)),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                          ),
                          child: Text('- Jual', style: GoogleFonts.poppins(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Text(
                  'Transaksi Terakhir',
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                StreamBuilder<List<TransactionModel>>(
                  stream: _transactionService.getTransactions(_userId, asset.id),
                  builder: (context, txSnapshot) {
                    if (txSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final List<TransactionModel> transactions = txSnapshot.data ?? [];
                    if (transactions.isEmpty) {
                      return Text('Belum ada transaksi', style: GoogleFonts.poppins(color: Colors.grey));
                    }
                    return Column(
                      children: transactions.take(5).map((tx) {
                        return TransactionCard(
                          transaction: tx,
                          onDelete: () => _transactionService.deleteTransaction(_userId, asset.id, tx.id),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 24),
                Center(
                  child: TextButton.icon(
                    onPressed: _deleteAsset,
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    label: Text('Hapus Aset Ini', style: GoogleFonts.poppins(color: Colors.redAccent)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, {Color valueColor = Colors.white}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(color: valueColor, fontSize: 16, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
