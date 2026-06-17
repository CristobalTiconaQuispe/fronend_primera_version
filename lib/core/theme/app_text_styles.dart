import 'package:flutter/material.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle titleBold(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: _scale(context, 20),
        fontWeight: FontWeight.bold,
        color: color,
      );

  static TextStyle subtitleSemiBold(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: _scale(context, 16),
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle bodyRegular(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: _scale(context, 14),
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle labelMedium(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: _scale(context, 12),
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle caption(BuildContext context, {Color? color}) =>
      TextStyle(
        fontSize: _scale(context, 11),
        fontWeight: FontWeight.w400,
        color: color,
      );

  static double _scale(BuildContext context, double size) {
    final textScale = MediaQuery.textScalerOf(context).scale(size);
    return textScale;
  }
}
