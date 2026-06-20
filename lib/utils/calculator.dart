import 'package:portotrack/models/transaction_model.dart';
import 'package:intl/intl.dart';

class AverageEntryCalculator {
  static Map<String, dynamic> calculateAverageEntry(List<TransactionModel> transactions) {
    double totalQuantity = 0;
    double totalInvested = 0;
    double totalRealizedPnL = 0;
    Map<String, double> updatedPnL = {};

    // Pastikan transaksi diurutkan dari yang paling lama ke yang terbaru
    // agar perhitungan rata-rata berurutan dengan benar.
    // Gunakan createdAt sebagai tie-breaker jika tanggalnya sama persis.
    transactions.sort((a, b) {
      int dateCompare = a.date.compareTo(b.date);
      if (dateCompare == 0) {
        return a.createdAt.compareTo(b.createdAt);
      }
      return dateCompare;
    });

    for (var tx in transactions) {
      if (tx.type.toLowerCase() == 'beli' || tx.type.toLowerCase() == 'buy') {
        totalQuantity += tx.quantity;
        totalInvested += (tx.quantity * tx.price);
      } else if (tx.type.toLowerCase() == 'jual' || tx.type.toLowerCase() == 'sell') {
        if (totalQuantity > 0) {
          // Saat jual, kita mengeluarkan aset sebesar qty jual
          // dengan harga rata-rata saat ini (bukan harga jual).
          // Harga jual hanya mempengaruhi realisasi PnL, bukan avg entry aset tersisa.
          double currentAvgEntry = totalInvested / totalQuantity;
          double currentPnL = (tx.price - currentAvgEntry) * tx.quantity;
          
          totalRealizedPnL += currentPnL;
          updatedPnL[tx.id] = currentPnL;

          totalQuantity -= tx.quantity;
          totalInvested -= (tx.quantity * currentAvgEntry);
        }
      }
    }

    double averageEntry = totalQuantity > 0 ? totalInvested / totalQuantity : 0;

    return {
      'metrics': {
        'totalQuantity': totalQuantity,
        'totalInvested': totalInvested,
        'averageEntry': averageEntry,
        'totalRealizedPnL': totalRealizedPnL,
      },
      'updatedPnL': updatedPnL,
    };
  }
}

class PortfolioCalculator {
  static Map<String, dynamic> calculateAverageEntry(List<TransactionModel> transactions) {
    return AverageEntryCalculator.calculateAverageEntry(transactions);
  }
  
  static String formatQuantity(double quantity) {
    if (quantity == quantity.roundToDouble()) {
      return quantity.toInt().toString();
    }
    return quantity.toStringAsFixed(4).replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  static String formatCurrency(double amount) {
    return 'Rp ${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }
}
