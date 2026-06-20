import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portotrack/utils/constants.dart';

/// Widget text field kustom dengan styling tema gelap PortoTrack.
///
/// Fitur:
/// - Latar belakang gelap (#1A1F3A) dengan border rounded
/// - Dukungan prefixIcon, suffixIcon, dan obscureText
/// - Label teks abu-abu yang jelas terbaca
/// - Animasi fokus dengan border teal
/// - Validasi input terintegrasi
///
/// Contoh penggunaan:
/// ```dart
/// CustomTextField(
///   label: 'Email',
///   hint: 'Masukkan email Anda',
///   prefixIcon: Icons.email_outlined,
///   keyboardType: TextInputType.emailAddress,
///   controller: emailController,
///   validator: (value) => value!.isEmpty ? 'Email wajib diisi' : null,
/// )
/// ```
class CustomTextField extends StatelessWidget {
  /// Label yang ditampilkan di atas text field
  final String? label;

  /// Teks placeholder di dalam text field
  final String? hint;

  /// Controller untuk mengelola nilai teks
  final TextEditingController? controller;

  /// Ikon di sebelah kiri text field
  final IconData? prefixIcon;

  /// Widget di sebelah kanan text field (misal: ikon toggle password)
  final Widget? suffixIcon;

  /// Apakah teks disembunyikan (untuk password)
  final bool obscureText;

  /// Jenis keyboard yang ditampilkan
  final TextInputType? keyboardType;

  /// Fungsi validasi input
  final String? Function(String?)? validator;

  /// Callback saat nilai berubah
  final void Function(String)? onChanged;

  /// Callback saat field di-submit
  final void Function(String)? onSubmitted;

  /// Focus node untuk kontrol fokus
  final FocusNode? focusNode;

  /// Apakah field hanya bisa dibaca
  final bool readOnly;

  /// Callback saat field ditekan (berguna untuk date picker, dll.)
  final VoidCallback? onTap;

  /// Jumlah baris maksimal (default: 1, set > 1 untuk multiline)
  final int maxLines;

  /// Jumlah baris minimal
  final int? minLines;

  /// Panjang maksimal karakter
  final int? maxLength;

  /// Aksi tombol pada keyboard (misal: TextInputAction.next)
  final TextInputAction? textInputAction;

  /// Formatter input (misal: hanya angka)
  final List<TextInputFormatter>? inputFormatters;

  /// Apakah field diaktifkan
  final bool enabled;

  /// Teks awal / nilai default
  final String? initialValue;

  /// Kapitalisasi teks
  final TextCapitalization textCapitalization;

  const CustomTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.readOnly = false,
    this.onTap,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.textInputAction,
    this.inputFormatters,
    this.enabled = true,
    this.initialValue,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label di atas text field
        if (label != null) ...[
          Text(
            label!,
            style: GoogleFonts.poppins(
              color: AppConstants.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
        ],

        // Text field utama
        TextFormField(
          controller: controller,
          initialValue: initialValue,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onSubmitted,
          focusNode: focusNode,
          readOnly: readOnly,
          onTap: onTap,
          maxLines: maxLines,
          minLines: minLines,
          maxLength: maxLength,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          enabled: enabled,
          textCapitalization: textCapitalization,
          style: GoogleFonts.poppins(
            color: AppConstants.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          cursorColor: AppConstants.accentTeal,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
              color: AppConstants.textHint,
              fontSize: 14,
            ),
            filled: true,
            fillColor: AppConstants.cardBg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),

            // Ikon awalan
            prefixIcon: prefixIcon != null
                ? Icon(
                    prefixIcon,
                    color: AppConstants.textSecondary,
                    size: 20,
                  )
                : null,

            // Widget akhiran
            suffixIcon: suffixIcon,

            // Border styling
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppConstants.fieldRadius),
              borderSide: const BorderSide(color: AppConstants.borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppConstants.fieldRadius),
              borderSide: const BorderSide(color: AppConstants.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppConstants.fieldRadius),
              borderSide: const BorderSide(
                color: AppConstants.accentTeal,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppConstants.fieldRadius),
              borderSide: const BorderSide(color: AppConstants.lossRed),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppConstants.fieldRadius),
              borderSide: const BorderSide(
                color: AppConstants.lossRed,
                width: 1.5,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppConstants.fieldRadius),
              borderSide: BorderSide(
                color: AppConstants.borderColor.withValues(alpha: 0.5),
              ),
            ),

            // Style error text
            errorStyle: GoogleFonts.poppins(
              color: AppConstants.lossRed,
              fontSize: 12,
            ),

            // Counter text (untuk maxLength)
            counterStyle: GoogleFonts.poppins(
              color: AppConstants.textHint,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}

/// Widget text field khusus untuk input password.
///
/// Menyediakan tombol toggle untuk menampilkan/menyembunyikan
/// password secara otomatis.
///
/// Contoh penggunaan:
/// ```dart
/// PasswordTextField(
///   label: 'Password',
///   hint: 'Masukkan password',
///   controller: passwordController,
/// )
/// ```
class PasswordTextField extends StatefulWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final void Function(String)? onSubmitted;

  const PasswordTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.validator,
    this.textInputAction,
    this.onSubmitted,
  });

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  /// Status apakah password sedang ditampilkan atau disembunyikan
  bool _isObscured = true;

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      label: widget.label,
      hint: widget.hint,
      controller: widget.controller,
      prefixIcon: Icons.lock_outline,
      obscureText: _isObscured,
      validator: widget.validator,
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
      suffixIcon: IconButton(
        icon: Icon(
          _isObscured ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: AppConstants.textSecondary,
          size: 20,
        ),
        onPressed: () {
          setState(() {
            _isObscured = !_isObscured;
          });
        },
      ),
    );
  }
}
