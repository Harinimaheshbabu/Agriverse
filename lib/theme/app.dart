import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primarySwatch: Colors.green,
    scaffoldBackgroundColor: Colors.white,

    // AppBar Theme
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.green,
      foregroundColor: Colors.white,
      elevation: 0,
    ),

    // Card Theme (FIXED)
   cardTheme: const CardThemeData(
  color: Colors.white,
  elevation: 2,
  shadowColor: Colors.black12,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(16)),
  ),
),


    // ListTile Theme
    listTileTheme: const ListTileThemeData(
      iconColor: Color(0xFF1B5E20),
      textColor: Colors.black87,
    ),
  );
}
