// lib/theme.dart
import 'package:flutter/material.dart';

class EC {
  static const indigo      = Color(0xFF4F46E5);
  static const indigoLight = Color(0xFFEEF2FF);
  static const indigoMid   = Color(0xFF818CF8);
  static const green       = Color(0xFF16A34A);
  static const greenLight  = Color(0xFFF0FDF4);
  static const red         = Color(0xFFDC2626);
  static const redLight    = Color(0xFFFEF2F2);
  static const amber       = Color(0xFFD97706);
  static const amberLight  = Color(0xFFFFFBEB);
  static const gray50      = Color(0xFFF9FAFB);
  static const gray100     = Color(0xFFF3F4F6);
  static const gray200     = Color(0xFFE5E7EB);
  static const gray400     = Color(0xFF9CA3AF);
  static const gray600     = Color(0xFF4B5563);
  static const gray800     = Color(0xFF1F2937);

  static ThemeData get theme => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: indigo),
    useMaterial3: true,
    scaffoldBackgroundColor: gray50,
    fontFamily: 'SF Pro Display',
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: gray800,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: gray800,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: IconThemeData(color: gray800),
    ),
    // FIX: CardTheme → CardThemeData (Flutter 3.x)
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: gray200, width: 0.5),
      ),
      margin: const EdgeInsets.only(bottom: 12),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: indigo,
      unselectedItemColor: gray400,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: indigo,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
  );
}

// ── Shared input decoration ────────────────────────────────────────────────────
InputDecoration ecInputDecoration(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: const TextStyle(color: EC.gray400, fontSize: 17),
  filled: true,
  fillColor: EC.gray50,
  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: EC.gray200, width: 1.5),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: EC.gray200, width: 1.5),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: EC.indigo, width: 1.5),
  ),
  errorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: EC.red, width: 1.5),
  ),
  focusedErrorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: EC.red, width: 1.5),
  ),
);

// ── Shared widgets ─────────────────────────────────────────────────────────────
class ECButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback? onPressed;
  final Color? color;
  const ECButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: loading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? EC.indigo,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        elevation: 0,
      ),
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Text(
              label,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
    ),
  );
}

class ECErrorBanner extends StatelessWidget {
  final String message;
  const ECErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: EC.redLight,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFFECACA), width: 0.5),
    ),
    child: Row(children: [
      const Icon(Icons.error_outline_rounded, color: EC.red, size: 20),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          message,
          style: const TextStyle(fontSize: 14, color: Color(0xFF991B1B)),
        ),
      ),
    ]),
  );
}

class ECSectionLabel extends StatelessWidget {
  final String text;
  const ECSectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: EC.gray400,
        letterSpacing: 0.8,
      ),
    ),
  );
}
