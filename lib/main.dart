import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'screens/home_shell.dart';

void main() => runApp(const FoodApp());

class FoodApp extends StatelessWidget {
  const FoodApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: kRestaurantName,
    theme: buildTheme(),
    debugShowCheckedModeBanner: false,
    home: const HomeShell(),
  );
}