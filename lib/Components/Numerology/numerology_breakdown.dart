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
    String root(int value) => 'Root @number'.trParams({'number': '$value'});
    return Container(
      padding: NumerologyStyles.cardPadding,
      decoration: NumerologyStyles.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NumerologyStyles.sectionTitle(
              util, Icons.format_list_bulleted_rounded, 'Letter breakdown'.tr),
          const SizedBox(height: 16),
          _chip(
              util,
              -1,
              '${'Overall'.tr}: ${result.compoundSum}',
              '${root(result.rootNumber)} · ${result.planetaryRuler ?? ''}',
              result.verdict,
              result.verdictLabel),
          for (var i = 0; i < words.length; i++) ...[
            const SizedBox(height: 12),
            _chip(
                util,
                i,
                '${words[i].token} = ${words[i].compoundSum}',
                '${root(words[i].rootNumber)} · ${words[i].ruler ?? ''}',
                words[i].verdict,
                words[i].verdictLabel),
          ],
          const SizedBox(height: 20),
          for (final word in visible) ...[
            _word(util, word),
            if (word != visible.last) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _chip(MyUtility util, int index, String title, String sub,
      String? verdict, String? verdictLabel) {
    final active = selected == index;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: active,
      button: true,
      child: InkWell(
        onTap: () => onSelect(index),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: NumerologyStyles.tile(active: active),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (index < 0)
                      const Icon(Icons.star_rounded,
                          size: 18, color: mainColor),
                    Text(title,
                        style: NumerologyStyles.bold(util,
                            size: util.fontSize15, color: numerologyInk)),
                    NumerologyVerdictBadge(
                        verdict: verdict, label: verdictLabel),
                  ]),
              const SizedBox(height: 4),
              Text(sub, style: NumerologyStyles.label(util)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _word(MyUtility util, NumerologyWordBreakdown word) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final letter in word.letters)
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: whiteColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: numerologyBorder),
              boxShadow: [
                BoxShadow(
                    color: blackColor.withValues(alpha: 0.05),
                    blurRadius: 2,
                    offset: const Offset(0, 1)),
              ],
            ),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(letter.character,
                  style: NumerologyStyles.bold(util,
                      size: util.fontSize15, color: numerologyInk)),
              Text('${letter.value}',
                  style:
                      NumerologyStyles.label(util).copyWith(color: mainColor)),
            ]),
          ),
        Container(
          margin: const EdgeInsets.only(left: 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
              color: numerologyIconBg,
              borderRadius: BorderRadius.circular(999)),
          child: Text('= ${word.compoundSum}',
              style: NumerologyStyles.bold(util,
                  size: util.fontSize15, color: numerologyInk)),
        ),
      ],
    );
  }
}
