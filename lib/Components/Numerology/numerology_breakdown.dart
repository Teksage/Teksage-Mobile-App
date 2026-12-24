import 'package:astro_prompt/Components/Numerology/numerology_styles.dart';
import 'package:astro_prompt/Components/Numerology/numerology_verdict_badge.dart';
import 'package:astro_prompt/Model/numerology_model.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// NAME mode: "Overall" + one chip per word, plus letter-by-letter values. `-1` = overall.
class NumerologyBreakdown extends StatelessWidget {
  final NumerologyResult result;
  final int selected;
  final ValueChanged<int> onSelect;

  const NumerologyBreakdown({
    super.key,
    required this.result,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);
    final words = result.wordBreakdowns;
    final visible = selected < 0 ? words : [words[selected]];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: NumerologyStyles.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Letter breakdown'.tr.toUpperCase(), style: NumerologyStyles.sectionTitle(util)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _chip(util, -1, '★ ${'Overall'.tr}: ${result.compoundSum}',
                '${'Root @number'.trParams({'number': '${result.rootNumber}'})} • ${result.planetaryRuler ?? ''}',
                result.verdict, result.verdictLabel),
            for (var i = 0; i < words.length; i++)
              _chip(util, i, '${words[i].token} = ${words[i].compoundSum}',
                  '${'Root @number'.trParams({'number': '${words[i].rootNumber}'})} • ${words[i].ruler ?? ''}',
                  words[i].verdict, words[i].verdictLabel),
          ]),
          const Divider(height: 24),
          Wrap(spacing: 12, runSpacing: 8, children: [
            for (final word in visible) _word(util, word),
          ]),
        ],
      ),
    );
  }

  Widget _chip(MyUtility util, int index, String title, String sub, String? verdict,
      String? verdictLabel) {
    final active = selected == index;
    return InkWell(
      onTap: () => onSelect(index),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: active ? mainColor.withValues(alpha: 0.08) : whiteColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: active ? mainColor : blackColor.withValues(alpha: 0.12), width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Text(title, style: NumerologyStyles.bold(util, size: util.fontSize13)),
              const SizedBox(width: 6),
              NumerologyVerdictBadge(verdict: verdict, label: verdictLabel),
            ]),
            Text(sub, style: NumerologyStyles.label(util)),
          ],
        ),
      ),
    );
  }

  Widget _word(MyUtility util, NumerologyWordBreakdown word) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final letter in word.letters)
          Container(
            constraints: const BoxConstraints(minWidth: 28),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: blackColor.withValues(alpha: 0.15)),
            ),
            child: Column(children: [
              Text(letter.character, style: NumerologyStyles.bold(util, size: util.fontSize12)),
              Text('${letter.value}',
                  style: NumerologyStyles.bold(util,
                      size: util.fontSize12, color: numerologyMixedText)),
            ]),
          ),
        Text('= ${word.compoundSum}',
            style: NumerologyStyles.bold(util, size: util.fontSize13, color: mainColor)),
      ],
    );
  }
}
