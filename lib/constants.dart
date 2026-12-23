import 'package:flutter/material.dart';


const Color kPrimaryColor = Color(0xFF7C4DFF);
const Color kAccentColor = Color(0xFFFFD740);
const Color kDarkBg = Color(0xFF0D0D12);
const Color kCardDark = Color(0xFF1A1A24);

const TextStyle kTitleStyle = TextStyle(
  fontSize: 22,
  fontWeight: FontWeight.bold,
);

const TextStyle kSubtitleStyle = TextStyle(
  fontSize: 14,
  color: Colors.grey,
);


InputDecoration kInputDecoration(String hintText, {IconData? icon}) {
  return InputDecoration(
    hintText: hintText,
    prefixIcon: icon != null ? Icon(icon, color: kPrimaryColor) : null,
    filled: true,
    fillColor: Colors.grey.withValues(alpha: 0.12),
    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: kPrimaryColor, width: 1.5),
    ),
  );
}
