import 'package:flutter/material.dart';

const String kRestaurantName = 'Pizza Nova';
const Color kPrimary = Color(0xFFC8102E);
const Color kAccent = Color(0xFFFFB81C);

/// App-wide theme based on the restaurant's brand colors.
ThemeData buildTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: kPrimary, secondary: kAccent),
  appBarTheme: const AppBarTheme(
    backgroundColor: kPrimary,
    foregroundColor: Colors.white,
  ),
);