import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portotrack/utils/constants.dart';
import 'package:portotrack/services/journal_service.dart';
import 'package:portotrack/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:portotrack/services/asset_service.dart';
import 'package:portotrack/models/journal_model.dart';
import 'package:portotrack/models/asset_model.dart';
import 'package:portotrack/widgets/custom_text_field.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// AddJournalScreen — Halaman tambah / edit jurnal trading.
///
/// Mode:
///   • TAMBAH — jika existingJournal == null
///   • EDIT   — jika existingJournal != null (form terisi data lama)
///
/// Fitur:
///   • Input judul, mood (chips), strategi, aset terkait (opsional), isi evaluasi
///   • Mood: Percaya Diri, Takut, Netral
///   • Dropdown aset terkait diambil dari stream AssetService
///   • Tombol simpan gradient
///   • Tombol hapus (merah) ditampilkan hanya di mode edit
/// ─────────────────────────────────────────────────────────────────────────────
class AddJournalScreen extends StatefulWidget {
  final JournalModel? existingJournal;

  const AddJournalScreen({super.key, this.existingJournal});

  @override
  State<AddJournalScreen> createState() => _AddJournalScreenState();
}

class _AddJournalScreenState extends State<AddJournalScreen> {
  // ── Controllers ────────────────────────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _strategyController = TextEditingController();
  final _contentController = TextEditingController();

  // ── Services ───────────────────────────────────────────────────────────────
  final JournalService _journalService = JournalService();
  final AssetService _assetService = AssetService();

  // ── State ──────────────────────────────────────────────────────────────────
  String _selectedMood = 'Netral';
  final String _userId = AuthService().getCurrentUser()?.uid ?? '';
  String? _selectedAssetId;
  bool _isLoading = false;

  bool get _isEditMode => widget.existingJournal != null;

  // ── Mood options ───────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _moods = [
    {
      'label': 'Percaya Diri',
      'value': 'confident',
      'icon': Icons.sentiment_very_satisfied_rounded,
      'color': const Color(0xFF00D4AA),
    },
    {
      'label': 'Netral',
      'value': 'neutral',
      'icon': Icons.sentiment_neutral_rounded,
      'color': const Color(0xFF4A90FF),
    },
    {
      'label': 'Takut',
      'value': 'fearful',
      'icon': Icons.sentiment_dissatisfied_rounded,
      'color': Colors.orangeAccent,
    },
  ];

  // ── Lifecycle ──────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();

    // Isi form jika mode edit
    if (_isEditMode) {
      final journal = widget.existingJournal!;
      _titleController.text = journal.title;
      _strategyController.text = journal.strategy;
      _contentController.text = journal.content;
      _selectedMood = journal.mood;
      _selectedAssetId = journal.assetId;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _strategyController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  // ── Simpan jurnal ──────────────────────────────────────────────────────────
  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final journal = JournalModel(
        id: _isEditMode ? widget.existingJournal!.id : '',
        title: _titleController.text.trim(),
        mood: _selectedMood,
        strategy: _strategyController.text.trim(),
        assetId: _selectedAssetId ?? '',
        transactionId: '',
        content: _contentController.text.trim(),
        createdAt: _isEditMode
            ? widget.existingJournal!.createdAt
            : Timestamp.now(),
        updatedAt: Timestamp.now(),
      );

      if (_isEditMode) {
        await _journalService.updateJournal(_userId, widget.existingJournal!.id, journal.toMap());
      } else {
        await _journalService.addJournal(_userId, journal);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? 'Jurnal berhasil diperbarui!'
                : 'Jurnal berhasil disimpan!',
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

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menyimpan: ${e.toString()}',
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
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Hapus jurnal ───────────────────────────────────────────────────────────
  Future<void> _handleDelete() async {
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
          'Apakah Anda yakin ingin menghapus jurnal ini? '
          'Tindakan ini tidak dapat dibatalkan.',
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
        await _journalService.deleteJournal(_userId, widget.existingJournal!.id);
        if (!mounted) return;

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
        Navigator.pop(context);
      } catch (e) {
        if (!mounted) return;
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
  }

  // ── UI ─────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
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
          _isEditMode ? 'Edit Jurnal' : 'Tambah Jurnal',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Judul ──────────────────────────────────────────────────
              _buildLabel('Judul'),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _titleController,
                hint: 'Contoh: Evaluasi Trading Harian',
                prefixIcon: Icons.title_rounded,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Judul wajib diisi' : null,
              ),

              const SizedBox(height: 24),

              // ── Mood chips ─────────────────────────────────────────────
              _buildLabel('Mood Saat Trading'),
              const SizedBox(height: 12),
              Row(
                children: _moods.map((mood) {
                  final isSelected = _selectedMood == mood['value'];
                  final Color moodColor = mood['color'] as Color;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _selectedMood = mood['value']);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? moodColor.withOpacity(0.2)
                              : AppTheme.cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? moodColor
                                : Colors.white.withOpacity(0.08),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              mood['icon'] as IconData,
                              size: 24,
                              color: isSelected
                                  ? moodColor
                                  : Colors.white.withOpacity(0.3),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              mood['label'] as String,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: isSelected
                                    ? moodColor
                                    : Colors.white.withOpacity(0.4),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              // ── Strategi ───────────────────────────────────────────────
              _buildLabel('Strategi'),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _strategyController,
                hint: 'Contoh: BTC Rebound dari Support',
                prefixIcon: Icons.psychology_rounded,
              ),

              const SizedBox(height: 24),

              // ── Aset terkait (opsional) ────────────────────────────────
              _buildLabel('Aset Terkait (Opsional)'),
              const SizedBox(height: 8),
              StreamBuilder<List<AssetModel>>(
                stream: _assetService.getAssets(_userId),
                builder: (context, snapshot) {
                  final assets = snapshot.data ?? [];

                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.08),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String?>(
                        value: _selectedAssetId,
                        isExpanded: true,
                        dropdownColor: AppTheme.cardBg,
                        hint: Text(
                          'Pilih aset (opsional)',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.3),
                          ),
                        ),
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Colors.white.withOpacity(0.5),
                        ),
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.white,
                        ),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text(
                              'Tidak ada',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.4),
                              ),
                            ),
                          ),
                          ...assets.map((asset) {
                            return DropdownMenuItem<String?>(
                              value: asset.id,
                              child: Text(
                                '${asset.name} (${asset.symbol})',
                                style: GoogleFonts.poppins(fontSize: 14),
                              ),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() => _selectedAssetId = value);
                        },
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // ── Isi Evaluasi ───────────────────────────────────────────
              _buildLabel('Isi Evaluasi'),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _contentController,
                hint:
                    'Tuliskan evaluasi, pembelajaran, dan refleksi Anda...',
                prefixIcon: Icons.article_outlined,
                maxLines: 8,
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Isi evaluasi wajib diisi';
                  }
                  if (v.length < 10) {
                    return 'Isi evaluasi minimal 10 karakter';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 32),

              // ── Tombol Simpan (gradient) ───────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 54,
                child: _isLoading
                    ? Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.accentTeal,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.accentBlue,
                              AppTheme.accentTeal,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.accentTeal.withOpacity(0.3),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _handleSave,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _isEditMode
                                    ? Icons.check_rounded
                                    : Icons.save_rounded,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _isEditMode
                                    ? 'Perbarui Jurnal'
                                    : 'Simpan Jurnal',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),

              // ── Tombol Hapus (hanya di mode edit) ──────────────────────
              if (_isEditMode) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: _handleDelete,
                    icon:
                        const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(
                      'Hapus Jurnal',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(
                        color: Colors.redAccent,
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ── Helper: label field ────────────────────────────────────────────────────
  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: Colors.white.withOpacity(0.7),
      ),
    );
  }
}
