import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:flutter/material.dart';

/// Verdict pill — [label] is already localized by the backend (`verdict_label`).
class NumerologyVerdictBadge extends StatelessWidget {
  final String? verdict;
  final String? label;

  const NumerologyVerdictBadge({super.key, this.verdict, this.label});

  @override
  Widget build(BuildContext context) {
    if (verdict == null || label == null) return const SizedBox.shrink();
    final (bg, fg) = switch (verdict) {
      'AUSPICIOUS' => (numerologyAuspiciousBg, numerologyAuspiciousText),
      'MIXED' => (numerologyMixedBg, numerologyMixedText),
      _ => (numerologyInauspiciousBg, numerologyInauspiciousText),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Text(label!,
          style: TextStyle(
              fontFamily: AppFont.get(FontType.bold), fontSize: 11, color: fg)),
    );
  }
}
