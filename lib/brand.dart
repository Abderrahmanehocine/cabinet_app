import 'package:flutter/material.dart';

// Shared look for the redesigned screens (same palette as the login screen).
const kInk = Color(0xFF0A3F40); // deep teal: titles, dark surfaces
const kTeal = Color(0xFF0F766E); // primary action
const kMint = Color(0xFF8FE3C8); // accent
const kPaper = Color(0xFFF3F7F6); // page background
const kLine = Color(0xFFD5E2DF); // borders

InputDecoration brandInput(String label, {IconData? icon, Widget? suffix}) {
  OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    labelText: label,
    alignLabelWithHint: true,
    floatingLabelStyle: const TextStyle(color: kTeal, fontWeight: FontWeight.w600),
    prefixIcon: icon == null ? null : Icon(icon, size: 21, color: kTeal),
    suffixIcon: suffix,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    border: border(kLine),
    enabledBorder: border(kLine),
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
