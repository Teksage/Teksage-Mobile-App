import 'package:astro_prompt/Components/Numerology/numerology_styles.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:astro_prompt/config/numerology_config.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Start card with sample inputs, or the "nothing to analyze" card (EMPTY mode).
class NumerologyEmptyState extends StatelessWidget {
  final bool noResult;
  final bool disabled;
  final void Function(String value, NumerologyInputKind kind)? onSample;

  const NumerologyEmptyState({super.key, this.onSample, this.disabled = false})
      : noResult = false;

  const NumerologyEmptyState.noResult({super.key})
      : noResult = true,
        disabled = false,
        onSample = null;

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: NumerologyStyles.card(),
      child: Column(children: [
        if (!noResult) ...[
          const Icon(Icons.spa_rounded, size: 64, color: mainColor),
          const SizedBox(height: 12),
        ],
        Text(
            noResult
                ? 'Nothing to analyze'.tr
                : 'Enter a name, date of birth or number'.tr,
            textAlign: TextAlign.center,
            style: NumerologyStyles.bold(util,
                size: util.fontSize18, color: numerologyInk)),
        const SizedBox(height: 12),
        Text(
            noResult
                ? 'Add at least one English letter or a number above zero.'.tr
                : 'Press Analyze (or Enter) when ready, or try a sample:'.tr,
            textAlign: TextAlign.center,
            style: NumerologyStyles.body(util)
                .copyWith(color: blackColor.withValues(alpha: 0.7))),
        if (!noResult) ...[
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (value, kind) in NumerologyConfig.samples)
                NumerologyStyles.pill(util,
                    label: value,
                    onTap: disabled ? null : () => onSample?.call(value, kind)),
            ],
          ),
        ],
      ]),
    );
  }
}
