import 'package:astro_prompt/Components/Numerology/numerology_styles.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Error (Retry), dirty (Revert) and empty-state banners.
class NumerologyStatusBanner extends StatelessWidget {
  final String message;
  final Color background;
  final Color foreground;
  final String? actionLabel;
  final VoidCallback? onAction;

  const NumerologyStatusBanner({
    super.key,
    required this.message,
    required this.background,
    required this.foreground,
    this.actionLabel,
    this.onAction,
  });

  factory NumerologyStatusBanner.error(
          {required String message, required VoidCallback? onRetry}) =>
      NumerologyStatusBanner(
        message: message,
        background: numerologyInauspiciousBg,
        foreground: numerologyInauspiciousText,
        actionLabel: 'Retry'.tr,
        onAction: onRetry,
      );

  factory NumerologyStatusBanner.dirty(
          {required String submitted, required VoidCallback onRevert}) =>
      NumerologyStatusBanner(
        message: 'Showing results for "@input". Press Analyze to update.'
            .trParams({'input': submitted}),
        background: numerologyMixedBg,
        foreground: numerologyMixedText,
        actionLabel: 'Revert'.tr,
        onAction: onRevert,
      );

  factory NumerologyStatusBanner.empty({bool noLetters = false}) => NumerologyStatusBanner(
        message: noLetters
            ? 'No letters or digits to analyze.'.tr
            : 'Enter a name, date of birth or number, then press Analyze.'.tr,
        background: whiteColor,
        foreground: blackColor.withValues(alpha: 0.6),
      );

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: foreground.withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        Expanded(
            child: Text(message, style: NumerologyStyles.bold(util, size: util.fontSize13, color: foreground))),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!, style: NumerologyStyles.bold(util, color: foreground)),
          ),
      ]),
    );
  }
}
