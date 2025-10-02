import 'package:flutter/material.dart';

class ReusableText extends StatelessWidget {
  final String text;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final double? letterSpacing;
  final double? lineHeight;

  const ReusableText(
    this.text, {
    super.key,
    this.fontSize,
    this.fontWeight,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.letterSpacing,
    this.lineHeight,
  });

  // Predefined styles for common use cases
  ReusableText.heading1(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : fontSize = 32,
        fontWeight = FontWeight.bold,
        letterSpacing = -0.5,
        lineHeight = 1.2;

  ReusableText.heading2(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : fontSize = 24,
        fontWeight = FontWeight.bold,
        letterSpacing = -0.25,
        lineHeight = 1.3;

  ReusableText.heading3(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : fontSize = 16,
        fontWeight = FontWeight.w600,
        letterSpacing = 0,
        lineHeight = 1.4;

  ReusableText.bodyLarge(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : fontSize = 16,
        fontWeight = FontWeight.normal,
        letterSpacing = 0.15,
        lineHeight = 1.5;

  ReusableText.bodyMedium(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    FontWeight? fontWeight,
  })  : fontSize = 14,
        fontWeight = fontWeight ?? FontWeight.normal,
        letterSpacing = 0.25,
        lineHeight = 1.43;

  ReusableText.bodySmall(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    FontWeight? fontWeight,
  })  : fontSize = 12,
        fontWeight = fontWeight ?? FontWeight.normal,
        letterSpacing = 0.4,
        lineHeight = 1.33;

  ReusableText.caption(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    FontWeight? fontWeight,
  })  : fontSize = 10,
        fontWeight = fontWeight ?? FontWeight.normal,
        letterSpacing = 0.4,
        lineHeight = 1.6;

  ReusableText.button(
    this.text, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : fontSize = 14,
        fontWeight = FontWeight.w500,
        letterSpacing = 1.25,
        lineHeight = 1.14;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color ?? Theme.of(context).textTheme.bodyMedium?.color,
        letterSpacing: letterSpacing,
        height: lineHeight,
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
