import 'package:flutter/material.dart';

const String kRestaurantName = 'Symposium';
const Color kPrimary = Color(0xFFD6B7EC);
const Color kAccent = Color(0xFFF6DA9B);

ThemeData buildTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: kPrimary, secondary: kAccent),
  appBarTheme: const AppBarTheme(
    backgroundColor: kPrimary,
    foregroundColor: Colors.black87,
  ),
);