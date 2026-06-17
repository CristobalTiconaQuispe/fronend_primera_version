import 'package:flutter/material.dart';

class ScreenSize {
  static double width(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double height(BuildContext context) =>
      MediaQuery.of(context).size.height;

  static bool isSmall(BuildContext context) => width(context) < 360;

  static bool isMedium(BuildContext context) =>
      width(context) >= 360 && width(context) <= 414;

  static bool isLarge(BuildContext context) => width(context) > 414;

  static double horizontalPadding(BuildContext context) =>
      width(context) * 0.05;

  static double verticalPadding(BuildContext context) =>
      height(context) * 0.02;

  static double cardWidth(BuildContext context) => width(context) * 0.9;
}
