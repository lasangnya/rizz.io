// ignore_for_file: file_names

import 'package:flutter/material.dart';

final appTheme = ThemeData(
  fontFamily: 'Roboto',
  colorScheme: const ColorScheme(
    primary: Color(0xFF756AB6), // Primary color
    secondary: Color(0xFFAC87C5), // Secondary color
    tertiary: Color(
        0xFFE0AED0), // Tertiary color (use 'tertiary' instead of 'tirtiary')
    surface: Color(0xFFFFE5E5), // You can customize this FFE5E5
    background: Colors.white, // You can customize this
    error: Colors.red, // Default error color
    onPrimary:
        Color(0xFF445069), // Color for text/icons on top of primary color
    onSecondary: Colors.white, // Color for text/icons on top of secondary color
    onSurface: Colors.black, // Color for text/icons on top of surface color
    onBackground:
        Colors.black, // Color for text/icons on top of background color
    onError: Colors.white, // Color for text/icons on top of error color
    brightness: Brightness.light, // Overall theme brightness
  ),

  /*textTheme: TextTheme(
    button: TextStyle(fontSize: 14.0, fontWeight: FontWeight.normal),
    bodyText1: TextStyle(fontSize: 16.0, fontWeight: FontWeight.normal),

    headline1: TextStyle(fontSize: 12.0, fontWeight: FontWeight.normal),
    headline2: TextStyle(fontSize: 10.0, fontWeight: FontWeight.normal),

  ),*/
);
