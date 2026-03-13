import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppText extends StatelessWidget {
  const AppText({
    super.key,
    required this.text,
    required this.color,
    required this.fontWeight,
    required this.size,
    this.overflow, this.maxLines, TextDecoration? decoration,
  });

  final String text;
  final Color color;
  final FontWeight? fontWeight;
  final double size;
  final TextOverflow? overflow;
  final int? maxLines;
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: maxLines,
      overflow: overflow,
      style: GoogleFonts.cairo(
        color: color,
        fontWeight: fontWeight,
        fontSize: size,
      ),
    );
  }
}
