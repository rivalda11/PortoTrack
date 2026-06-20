import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:portotrack/models/asset_model.dart';
import 'package:portotrack/models/transaction_model.dart';
import 'package:portotrack/services/asset_service.dart';
import 'package:portotrack/services/auth_service.dart';
import 'package:portotrack/services/transaction_service.dart';
import 'package:portotrack/utils/constants.dart';
import 'package:portotrack/widgets/custom_text_field.dart';

class AddTransactionScreen extends StatefulWidget {
  final AssetModel? initialAsset;
  final bool isSell;

  const AddTransactionScreen({super.key, this.initialAsset, this.isSell = false});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _assetService = AssetService();
  final _transactionService = TransactionService();
  final _userId = AuthService().getCurrentUser()?.uid ?? '';
  
  String _selectedType = 'Cryptocurrency';
  final List<String> _types = ['Cryptocurrency', 'Saham', 'Emas Digital'];
  
  bool _isBuy = true;
  DateTime _selectedDate = DateTime.now();

  final _nameController = TextEditingController();
  final _symbolController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _exchangeController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isBuy = !widget.isSell;
    if (widget.initialAsset != null) {
      _nameController.text = widget.initialAsset!.name;
      _symbolController.text = widget.initialAsset!.symbol;
      if (_types.contains(widget.initialAsset!.type)) {
        _selectedType = widget.initialAsset!.type;
      }
      if (widget.isSell) {
        // Otomatis isi kuantitas maksimum yang dimiliki jika mau jual semua
        // tapi biarkan user yang mengetik jika hanya jual sebagian
      }
    }
  }

  void _saveTransaction() async {
    if (_nameController.text.isEmpty ||
        _symbolController.text.isEmpty ||
        _quantityController.text.isEmpty ||
        _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi field yang wajib')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final symbol = _symbolController.text.trim().toUpperCase();
      final platform = _exchangeController.text.trim().isEmpty 
          ? 'LAINNYA' 
          : _exchangeController.text.trim().toUpperCase();
      
      // Cari apakah aset sudah ada berdasarkan simbol DAN platform
      String assetId = '';
      final existingAssets = await _assetService.getAssets(_userId).first;
      final asset = existingAssets.cast<AssetModel?>().firstWhere(
            (a) => a?.symbol == symbol && a?.platform == platform,
            orElse: () => null,
          );

      if (asset != null) {
        assetId = asset.id;
      } else {
        // Buat aset baru jika belum ada
        final newAsset = AssetModel(
          id: '',
          name: _nameController.text.trim(),
          symbol: symbol,
          type: _selectedType,
          platform: platform,
          totalQuantity: 0,
          averageEntry: 0,
          totalInvested: 0,
          createdAt: Timestamp.now(),
          updatedAt: Timestamp.now(),
        );
        assetId = await _assetService.addAsset(_userId, newAsset);
      }

      // Buat transaksi
      final qty = double.tryParse(_quantityController.text) ?? 0;
      final price = double.tryParse(_priceController.text) ?? 0;
      
      final tx = TransactionModel(
        id: '',
        type: _isBuy ? 'buy' : 'sell',
        quantity: qty,
        price: price,
        totalValue: qty * price,
        exchange: _exchangeController.text,
        date: Timestamp.fromDate(_selectedDate),
        notes: _notesController.text,
        createdAt: Timestamp.now(),
      );

      await _transactionService.addTransaction(_userId, assetId, tx);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaksi berhasil ditambahkan')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _symbolController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _exchangeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Tambah Transaksi', style: GoogleFonts.poppins(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Toggle Beli/Jual
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isBuy = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: _isBuy ? AppTheme.accentTeal.withOpacity(0.2) : AppTheme.cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _isBuy ? AppTheme.accentTeal : Colors.transparent),
                      ),
                      child: Center(
                        child: Text(
                          'BELI',
                          style: GoogleFonts.poppins(
                            color: _isBuy ? AppTheme.accentTeal : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isBuy = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: !_isBuy ? Colors.redAccent.withOpacity(0.2) : AppTheme.cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: !_isBuy ? Colors.redAccent : Colors.transparent),
                      ),
                      child: Center(
                        child: Text(
                          'JUAL',
                          style: GoogleFonts.poppins(
                            color: !_isBuy ? Colors.redAccent : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Dropdown Jenis Aset
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedType,
                  dropdownColor: AppTheme.cardBg,
                  style: GoogleFonts.poppins(color: Colors.white),
                  isExpanded: true,
                  items: _types.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    if (newValue != null) setState(() => _selectedType = newValue);
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: CustomTextField(
                    controller: _nameController,
                    label: 'Nama Aset',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 1,
                  child: CustomTextField(
                    controller: _symbolController,
                    label: 'Simbol',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _quantityController,
                    label: 'Jumlah Unit',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: _priceController,
                    label: 'Harga (Rp)',
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            CustomTextField(
              controller: _exchangeController,
              label: 'Platform/Aplikasi (Misal: Indodax, Ajaib)',
            ),
            const SizedBox(height: 16),
            
            GestureDetector(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  final now = DateTime.now();
                  setState(() {
                    _selectedDate = DateTime(
                      date.year,
                      date.month,
                      date.day,
                      now.hour,
                      now.minute,
                      now.second,
                    );
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Colors.grey),
                    const SizedBox(width: 16),
                    Text(
                      DateFormat('dd MMM yyyy').format(_selectedDate),
                      style: GoogleFonts.poppins(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            CustomTextField(
              controller: _notesController,
              label: 'Catatan (Opsional)',
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton(
                      onPressed: _saveTransaction,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                      ),
                      child: Text('Simpan Transaksi', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
