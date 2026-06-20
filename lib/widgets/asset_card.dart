import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portotrack/models/asset_model.dart';
import 'package:portotrack/utils/calculator.dart';
import 'package:portotrack/utils/constants.dart';

/// Widget kartu aset untuk ditampilkan di daftar dashboard.
///
/// Menampilkan informasi ringkas aset termasuk:
/// - Ikon jenis aset (crypto/saham/emas) dengan warna berbeda
/// - Nama dan simbol aset
/// - Rata-rata harga beli (Average Entry)
/// - Total modal yang diinvestasikan
///
/// Mendukung callback [onTap] untuk navigasi ke halaman detail.
///
/// Contoh penggunaan:
/// ```dart
/// AssetCard(
///   asset: assetModel,
///   onTap: () => Navigator.push(context, ...),
/// )
/// ```
class AssetCard extends StatelessWidget {
  /// Model data aset yang akan ditampilkan
  final AssetModel asset;

  /// Callback saat kartu ditekan
  final VoidCallback? onTap;

  const AssetCard({
    super.key,
    required this.asset,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
            // Ikon jenis aset
            _buildAssetIcon(),
            const SizedBox(width: 14),

            // Informasi nama dan simbol
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge Platform
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    margin: const EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(
                      color: AppConstants.accentBlue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      asset.platform.toUpperCase(),
                      style: GoogleFonts.poppins(
                        color: AppConstants.accentBlue,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  
                  // Nama aset
                  Text(
                    asset.name,
                    style: GoogleFonts.poppins(
                      color: AppConstants.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),

                  // Simbol dan jenis aset
                  Row(
                    children: [
                      Text(
                        asset.symbol.toUpperCase(),
                        style: GoogleFonts.poppins(
                          color: AppConstants.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildTypeChip(),
                    ],
                  ),
                ],
              ),
            ),

            // Informasi finansial
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Label: Avg. Entry
                Text(
                  'Avg. Entry',
                  style: GoogleFonts.poppins(
                    color: AppConstants.textHint,
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 2),

                // Nilai Average Entry
                Text(
                  PortfolioCalculator.formatCurrency(asset.averageEntry),
                  style: GoogleFonts.poppins(
                    color: AppConstants.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),

                // Label: Total Investasi
                Text(
                  'Total Investasi',
                  style: GoogleFonts.poppins(
                    color: AppConstants.textHint,
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 2),

                // Nilai Total Investasi
                Text(
                  PortfolioCalculator.formatCurrency(asset.totalInvested),
                  style: GoogleFonts.poppins(
                    color: AppConstants.accentTeal,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(width: 8),

            // Ikon chevron navigasi
            const Icon(
              Icons.chevron_right_rounded,
              color: AppConstants.textHint,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  /// Membangun ikon lingkaran berdasarkan jenis aset.
  ///
  /// Setiap jenis aset memiliki ikon dan warna yang berbeda:
  /// - Crypto: ikon currency_bitcoin, warna oranye
  /// - Saham: ikon candlestick_chart, warna biru
  /// - Emas: ikon diamond, warna kuning emas
  Widget _buildAssetIcon() {
    final iconData = _getAssetIcon();
    final iconColor = _getAssetColor();

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        iconData,
        color: iconColor,
        size: 24,
      ),
    );
  }

  /// Membangun chip kecil penanda jenis aset.
  Widget _buildTypeChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: _getAssetColor().withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        _getAssetTypeLabel(),
        style: GoogleFonts.poppins(
          color: _getAssetColor(),
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// Mendapatkan ikon berdasarkan jenis aset.
  IconData _getAssetIcon() {
    switch (asset.type) {
      case 'Cryptocurrency':
        return Icons.currency_bitcoin;
      case 'Saham':
        return Icons.candlestick_chart_outlined;
      case 'Emas Digital':
        return Icons.diamond_outlined;
      default:
        return Icons.account_balance_wallet;
    }
  }

  /// Mendapatkan warna berdasarkan jenis aset.
  Color _getAssetColor() {
    switch (asset.type) {
      case 'Cryptocurrency':
        return const Color(0xFFF7931A); // Oranye Bitcoin
      case 'Saham':
        return AppConstants.accentBlue; // Biru
      case 'Emas Digital':
        return const Color(0xFFFFD700); // Emas
      default:
        return AppConstants.accentTeal;
    }
  }

  /// Mendapatkan label jenis aset dalam Bahasa Indonesia.
  String _getAssetTypeLabel() {
    switch (asset.type) {
      case 'Cryptocurrency':
        return 'KRIPTO';
      case 'Saham':
        return 'SAHAM';
      case 'Emas Digital':
        return 'EMAS';
      default:
        return 'ASET';
    }
  }
}
