import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Error (Retry) and dirty (Revert) banners.
class NumerologyStatusBanner extends StatelessWidget {
  final String message;
  final Color background;
  final Color foreground;
  final Color ring;
  final String actionLabel;
  final VoidCallback? onAction;

  const NumerologyStatusBanner({
    super.key,
    required this.message,
    required this.background,
    required this.foreground,
    required this.ring,
    required this.actionLabel,
    this.onAction,
  });

  factory NumerologyStatusBanner.error(
          {required String message, required VoidCallback? onRetry}) =>
      NumerologyStatusBanner(
        message: message,
        background: numerologyInauspiciousBg,
        foreground: numerologyInauspiciousText,
        ring: numerologyInauspiciousRing,
        actionLabel: 'Retry'.tr,
        onAction: onRetry,
      );

  factory NumerologyStatusBanner.dirty({required VoidCallback onRevert}) =>
      NumerologyStatusBanner(
        message: 'Input changed — press Analyze to update results.'.tr,
        background: numerologyMixedBg,
        foreground: numerologyMixedText,
        ring: numerologyMixedRing,
        actionLabel: 'Revert'.tr,
        onAction: onRevert,
      );

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ring),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          Text(message,
              style: TextStyle(
                  fontFamily: AppFont.get(FontType.medium),
                  fontSize: util.fontSize14,
                  color: foreground)),
          OutlinedButton(
            onPressed: onAction,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 28),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              side: BorderSide(color: foreground),
              foregroundColor: foreground,
            ),
            child: Text(actionLabel,
                style: TextStyle(
                    fontFamily: AppFont.get(FontType.semiBold),
                    fontSize: util.fontSize12)),
          ),
        ],
      ),
    );
  }
}
