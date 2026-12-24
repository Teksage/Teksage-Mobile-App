import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:flutter/material.dart';

/// Shared decorations / text styles for the Numerology screen.
class NumerologyStyles {
  static BoxDecoration card() => BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: mainColor.withValues(alpha: 0.3), width: 2),
      );

  static BoxDecoration tile() => BoxDecoration(
        color: mainColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: mainColor.withValues(alpha: 0.15)),
      );

  static TextStyle sectionTitle(MyUtility util) => TextStyle(
        fontFamily: AppFont.get(FontType.bold),
        fontSize: util.fontSize12,
        color: mainColor,
        letterSpacing: 0.6,
      );

  static TextStyle label(MyUtility util) => TextStyle(
        fontFamily: AppFont.get(FontType.semiBold),
        fontSize: util.fontSize12,
        color: blackColor.withValues(alpha: 0.6),
      );

  static TextStyle value(MyUtility util) => TextStyle(
        fontFamily: AppFont.get(FontType.bold),
        fontSize: util.fontSize19,
        color: blackColor,
      );

  static TextStyle body(MyUtility util) => TextStyle(
        fontFamily: AppFont.get(FontType.regular),
        fontSize: util.fontSize14,
        color: blackColor.withValues(alpha: 0.8),
        height: 1.45,
      );

  static TextStyle bold(MyUtility util, {double? size, Color? color}) => TextStyle(
        fontFamily: AppFont.get(FontType.bold),
        fontSize: size ?? util.fontSize14,
        color: color ?? blackColor,
      );

  static Widget pill(MyUtility util,
      {required String label, required VoidCallback? onTap}) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 34),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        shape: const StadiumBorder(),
        side: BorderSide(color: blackColor.withValues(alpha: 0.15)),
        foregroundColor: blackColor,
      ),
      child: Text(label,
          style: TextStyle(
              fontFamily: AppFont.get(FontType.medium), fontSize: util.fontSize12)),
    );
  }
}
