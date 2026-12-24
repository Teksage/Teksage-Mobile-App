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
          const SizedBox(height: 16),
          NumerologyBreakdown(
              result: result, selected: selected, onSelect: onSelect),
        ],
        _readings(util),
      ],
    );
  }

  Widget _summary(MyUtility util) {
    final tiles = _tiles(util);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 20),
      decoration: NumerologyStyles.card(),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < tiles.length; i++) ...[
              if (i > 0)
                const VerticalDivider(width: 1, color: numerologyBorder),
              Expanded(child: tiles[i]),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _tiles(MyUtility util) {
    if (result.mode == 'DOB') {
      return [
        _tile(
            util,
            Icons.eco_outlined,
            'Birth day number'.tr,
            '${result.birthDayNumber} → ${result.birthDayRoot}',
            result.birthDayRuler),
        _tile(
            util,
            Icons.hexagon_rounded,
            'Destiny number'.tr,
            '${result.compoundSum} → ${result.rootNumber}',
            result.planetaryRuler,
            verdict: true),
      ];
    }
    final wrapped = result.wrappedCompoundNumber;
    return [
      _tile(
          util,
          Icons.hexagon_rounded,
          'Compound number'.tr,
          '${result.compoundSum}',
          wrapped == null
              ? null
              : 'Above 108 — read as compound @number'
                  .trParams({'number': '$wrapped'}),
          verdict: true),
      _tile(util, Icons.eco_outlined, 'Root number'.tr, '${result.rootNumber}',
          '${result.compoundSum} → ${result.rootNumber}'),
      _tile(util, Icons.public_rounded, 'Planetary ruler'.tr,
          result.planetaryRuler ?? '', null),
    ];
  }

  Widget _tile(
      MyUtility util, IconData icon, String label, String value, String? sub,
      {bool verdict = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          NumerologyStyles.iconCircle(icon, size: 36, iconSize: 20),
          const SizedBox(height: 8),
          SizedBox(
            height: 28,
            child: Text(label.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 2,
                style: NumerologyStyles.label(util).copyWith(
                    fontSize: util.fontSize10,
                    letterSpacing: 0.4,
                    color: blackColor.withValues(alpha: 0.65))),
          ),
          if (verdict) ...[
            NumerologyVerdictBadge(
                verdict: result.verdict, label: result.verdictLabel),
            const SizedBox(height: 4),
          ],
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: NumerologyStyles.value(util)),
          ),
          if (sub != null && sub.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(sub,
                textAlign: TextAlign.center,
                style: NumerologyStyles.label(util)),
          ],
        ],
      ),
    );
  }

  Widget _readings(MyUtility util) {
    final word = selected >= 0 && selected < result.wordBreakdowns.length
        ? result.wordBreakdowns[selected]
        : null;
    String compound(Object n) =>
        'Compound number @number'.trParams({'number': '$n'});
    final items = <(String, String?, String?, String?)>[
      if (word != null)
        (
          '${word.token} — ${compound(word.compoundSum)}',
          word.compoundReading,
          word.verdict,
          word.verdictLabel
        )
      else ...[
        (
          compound(result.wrappedCompoundNumber ?? result.compoundSum),
          result.compoundReading,
          result.verdict,
          result.verdictLabel
        ),
        (
          '${'Planetary ruler'.tr}: ${result.planetaryRuler ?? ''}',
          result.rulerReading,
          null,
          null
        ),
        if (result.mode == 'DOB') ...[
          (
            'Birth day number @number'
                .trParams({'number': '${result.birthDayNumber}'}),
            result.birthDayCompoundReading,
            null,
            null
          ),
          (
            '${'Birth day ruler'.tr}: ${result.birthDayRuler ?? ''}',
            result.birthDayRulerReading,
            null,
            null
          ),
        ],
      ],
    ].where((item) => (item.$2 ?? '').isNotEmpty).toList();
    if (items.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: NumerologyStyles.cardPadding,
      decoration: NumerologyStyles.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NumerologyStyles.sectionTitle(
              util, Icons.menu_book_outlined, 'Readings'.tr),
          for (final item in items) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: numerologyTileBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: numerologyTileRing),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(item.$1,
                            style: NumerologyStyles.bold(util,
                                size: util.fontSize15, color: numerologyInk)),
                        NumerologyVerdictBadge(
                            verdict: item.$3, label: item.$4),
                      ]),
                  const SizedBox(height: 8),
                  Text(item.$2!, style: NumerologyStyles.body(util)),
                ],
              ),
            ),
          ],
          if (result.languageFallback) ...[
            const SizedBox(height: 12),
            Text(
                'Some readings are shown in English until translations are available.'
                    .tr,
                style: NumerologyStyles.label(util)
                    .copyWith(color: blackColor.withValues(alpha: 0.55))),
          ],
        ],
      ),
    );
  }
}
