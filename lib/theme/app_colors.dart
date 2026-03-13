import 'package:flutter/material.dart';

class AppColors {
  static const Color red = Colors.red;
  static const Color blue = Colors.blue;
  
  static Color background(BuildContext context) => 
      Theme.of(context).brightness == Brightness.dark ? const Color(0xFF121212) : Colors.white;

  static Color surface(BuildContext context) => 
      Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1E1E1E) : Colors.grey[50]!;

  static Color text(BuildContext context) => 
      Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black;

  static Color subText(BuildContext context) => 
      Theme.of(context).brightness == Brightness.dark ? Colors.grey[400]! : Colors.grey[600]!;

  static Color card(BuildContext context) => 
      Theme.of(context).brightness == Brightness.dark ? const Color(0xFF2C2C2C) : const Color.fromARGB(40, 255, 62, 62);

  static const Color black = Colors.black;
  static const Color white = Colors.white;
  static const Color grey = Colors.grey;
  static const Color redBac = Color.fromARGB(40, 255, 62, 62);
  static const Color blue0 = Color.fromARGB(255, 196, 225, 248);
}