import 'package:astro_prompt/Components/Numerology/numerology_breakdown.dart';
import 'package:astro_prompt/Components/Numerology/numerology_styles.dart';
import 'package:astro_prompt/Components/Numerology/numerology_verdict_badge.dart';
import 'package:astro_prompt/Model/numerology_model.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Summary cards + (NAME) word breakdown + readings. Word chips are local state — 0 API calls.
class NumerologyResultView extends StatelessWidget {
  final NumerologyResult result;
  final int selected;
  final ValueChanged<int> onSelect;

  const NumerologyResultView({
    super.key,
    required this.result,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _summary(util),
        if (result.mode == 'NAME' && result.wordBreakdowns.isNotEmpty) ...[
          const SizedBox(height: 12),
          NumerologyBreakdown(result: result, selected: selected, onSelect: onSelect),
        ],
        const SizedBox(height: 12),
        _readings(util),
      ],
    );
  }

  Widget _summary(MyUtility util) {
    final tiles = _tiles(util);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
      decoration: NumerologyStyles.card(),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < tiles.length; i++) ...[
              if (i > 0) VerticalDivider(width: 1, color: blackColor.withValues(alpha: 0.1)),
              Expanded(child: tiles[i]),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _tiles(MyUtility util) {
    final isDob = result.mode == 'DOB';
    return isDob
        ? [
            _tile(util, Icons.eco_outlined, 'Birth day number'.tr,
                '${result.birthDayNumber} → ${result.birthDayRoot}', result.birthDayRuler),
            _tile(util, Icons.stars_rounded, 'Destiny number'.tr,
                '${result.compoundSum} → ${result.rootNumber}', result.planetaryRuler,
                verdict: true),
          ]
        : [
            _tile(
                util,
                Icons.stars_rounded,
                'Compound number'.tr,
                '${result.compoundSum}',
                result.wrappedCompoundNumber == null
                    ? null
                    : 'Above 108 — read as compound @number'
                        .trParams({'number': '${result.wrappedCompoundNumber}'}),
                verdict: true),
            _tile(util, Icons.eco_outlined, 'Root number'.tr, '${result.rootNumber}',
                '${result.compoundSum} → ${result.rootNumber}'),
            _tile(util, Icons.public_rounded, 'Planetary ruler'.tr,
                result.planetaryRuler ?? '', null),
          ];
  }

  Widget _tile(MyUtility util, IconData icon, String label, String value, String? sub,
      {bool verdict = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
                color: mainColor.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: Icon(icon, color: mainColor, size: 22),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 30,
            child: Text(label.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 2,
                style: NumerologyStyles.label(util).copyWith(fontSize: util.fontSize10)),
          ),
          if (verdict) ...[
            NumerologyVerdictBadge(verdict: result.verdict, label: result.verdictLabel),
            const SizedBox(height: 4),
          ],
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: NumerologyStyles.value(util)),
          ),
          if (sub != null && sub.isNotEmpty)
            Text(sub, textAlign: TextAlign.center, style: NumerologyStyles.label(util)),
        ],
      ),
    );
  }

  Widget _readings(MyUtility util) {
    final word = selected >= 0 && selected < result.wordBreakdowns.length
        ? result.wordBreakdowns[selected]
        : null;
    final items = <(String, String?, String?, String?)>[
      if (word != null)
        ('${word.token} — ${'Compound number @number'.trParams({'number': '${word.compoundSum}'})}',
            word.compoundReading, word.verdict, word.verdictLabel)
      else ...[
        ('Compound number @number'.trParams(
                {'number': '${result.wrappedCompoundNumber ?? result.compoundSum}'}),
            result.compoundReading, result.verdict, result.verdictLabel),
        ('${'Planetary ruler'.tr}: ${result.planetaryRuler ?? ''}', result.rulerReading,
            null, null),
        if (result.mode == 'DOB') ...[
          ('Birth day number @number'.trParams({'number': '${result.birthDayNumber}'}),
              result.birthDayCompoundReading, null, null),
          ('${'Birth day ruler'.tr}: ${result.birthDayRuler ?? ''}',
              result.birthDayRulerReading, null, null),
        ],
      ],
    ].where((item) => (item.$2 ?? '').isNotEmpty).toList();
    if (items.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: NumerologyStyles.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Readings'.tr.toUpperCase(), style: NumerologyStyles.sectionTitle(util)),
          for (final item in items) ...[
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: Text(item.$1, style: NumerologyStyles.bold(util))),
              NumerologyVerdictBadge(verdict: item.$3, label: item.$4),
            ]),
            const SizedBox(height: 4),
            Text(item.$2!, style: NumerologyStyles.body(util)),
          ],
          if (result.languageFallback) ...[
            const SizedBox(height: 10),
            Text('Some readings are shown in English until translations are available.'.tr,
                style: NumerologyStyles.label(util)),
          ],
        ],
      ),
    );
  }
}
