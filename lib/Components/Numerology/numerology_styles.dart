import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:flutter/material.dart';

/// Shared decorations / text styles for the Numerology screen (mirrors the website tokens).
class NumerologyStyles {
  static const EdgeInsets cardPadding = EdgeInsets.all(20);

  static BoxDecoration card() => BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: mainColor.withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, 4)),
        ],
      );

  static BoxDecoration tile({bool active = false}) => BoxDecoration(
        color: active ? numerologyIconBg : numerologyTileBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: active ? mainColor : numerologyTileRing, width: 2),
      );

  static Widget iconCircle(IconData icon,
          {double size = 44, double iconSize = 20}) =>
      Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
            color: numerologyIconBg, shape: BoxShape.circle),
        child: Icon(icon, color: mainColor, size: iconSize),
      );

  static Widget sectionTitle(MyUtility util, IconData icon, String text) =>
      Row(children: [
        Icon(icon, size: 16, color: numerologyInk),
        const SizedBox(width: 8),
        Text(text.toUpperCase(),
            style: TextStyle(
              fontFamily: AppFont.get(FontType.bold),
              fontSize: util.fontSize13,
              color: numerologyInk,
              letterSpacing: 0.6,
            )),
      ]);

  static TextStyle label(MyUtility util) => TextStyle(
        fontFamily: AppFont.get(FontType.semiBold),
        fontSize: util.fontSize12,
        color: blackColor.withValues(alpha: 0.6),
      );

  static TextStyle value(MyUtility util) => TextStyle(
        fontFamily: AppFont.get(FontType.extraBold),
        fontSize: util.fontSize20,
        color: numerologyInk,
        height: 1.2,
      );

  static TextStyle body(MyUtility util) => TextStyle(
        fontFamily: AppFont.get(FontType.regular),
        fontSize: util.fontSize14,
        color: blackColor.withValues(alpha: 0.85),
        height: 1.6,
      );

  static TextStyle bold(MyUtility util, {double? size, Color? color}) =>
      TextStyle(
        fontFamily: AppFont.get(FontType.bold),
        fontSize: size ?? util.fontSize14,
        color: color ?? blackColor,
      );

  static Widget pill(MyUtility util,
      {required String label, required VoidCallback? onTap}) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        shape: const StadiumBorder(),
        backgroundColor: whiteColor,
        side: const BorderSide(color: numerologyBorder),
        foregroundColor: blackColor.withValues(alpha: 0.8),
      ),
      child: Text(label,
          style: TextStyle(
              fontFamily: AppFont.get(FontType.medium),
              fontSize: util.fontSize14)),
    );
  }
}
