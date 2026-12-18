import 'package:flutter/material.dart';

import 'l10n.dart';
import 'theme.dart';

// Shared look for the redesigned screens (same palette as the login screen).
const kInk = Color(0xFF0A3F40); // deep teal: titles, dark surfaces
const kTeal = Color(0xFF0F766E); // primary action
const kMint = Color(0xFF8FE3C8); // accent
const kPaper = Color(0xFFF3F7F6); // page background
const kLine = Color(0xFFD5E2DF); // borders

Color get brandPaper =>
    themeController.isDark ? const Color(0xFF090D0C) : kPaper;
Color get brandSurface =>
    themeController.isDark ? const Color(0xFF111816) : Colors.white;
Color get brandText => themeController.isDark ? const Color(0xFFF1F5F4) : kInk;
Color get brandLine => themeController.isDark ? const Color(0xFF2C3734) : kLine;

InputDecoration brandInput(String label, {IconData? icon, Widget? suffix}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    labelText: label,
    alignLabelWithHint: true,
    floatingLabelStyle: const TextStyle(
      color: kTeal,
      fontWeight: FontWeight.w600,
    ),
    prefixIcon: icon == null ? null : Icon(icon, size: 21, color: kTeal),
    suffixIcon: suffix,
    filled: true,
    fillColor: brandSurface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    border: border(brandLine),
    enabledBorder: border(brandLine),
    focusedBorder: border(kTeal, 1.8),
    errorBorder: border(Colors.red.shade400),
    focusedErrorBorder: border(Colors.red.shade400, 1.8),
  );
}

final ButtonStyle brandButton = FilledButton.styleFrom(
  backgroundColor: kTeal,
  foregroundColor: Colors.white,
  minimumSize: const Size.fromHeight(56),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
);

/// "Karim Benali" -> "KB", "Karim" -> "K", "" -> "?"
String initialsOf(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  final first = parts.first[0];
  final second = parts.length > 1 ? parts.last[0] : '';
  return (first + second).toUpperCase();
}

/// Small uppercase section title used in forms.
Widget brandSection(String text) => Padding(
  padding: const EdgeInsets.only(top: 24, bottom: 10),
  child: Text(
    text.toUpperCase(),
    style: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w800,
      color: kTeal,
      letterSpacing: 1,
    ),
  ),
);

/// Tappable field for dates, times and other pickers.
Widget pickerTile({
  required IconData icon,
  required String label,
  required String? value,
  required VoidCallback onTap,
  String? placeholder,
}) {
  final has = value != null;
  return Material(
    color: brandSurface,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: has ? kTeal : brandLine, width: has ? 1.5 : 1),
    ),
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: kTeal),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value ?? trGlobal(placeholder ?? 'Choisir'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: has ? kInk : Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Kept for compatibility. HomeShell now lifts every tab's floating action button
/// above the nav bar by itself, so this is just the normal bottom-right position.
class FabAboveNavBar extends FloatingActionButtonLocation {
  const FabAboveNavBar();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry g) =>
      FloatingActionButtonLocation.endFloat.getOffset(g);
}

/// Standard text field in the brand style (icon, rounded, white).
Widget brandField(
  TextEditingController controller,
  String label, {
  IconData? icon,
  String? Function(String?)? validator,
  TextInputType? keyboard,
  int maxLines = 1,
  bool obscure = false,
  Widget? suffix,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 14),
  child: TextFormField(
    controller: controller,
    validator: validator,
    keyboardType: keyboard,
    obscureText: obscure,
    maxLines: obscure ? 1 : maxLines,
    decoration: brandInput(label, icon: icon, suffix: suffix),
  ),
);
