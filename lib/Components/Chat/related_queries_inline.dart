import 'dart:io';

import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/customShimmer.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Follow-up suggestions rendered inline under the latest bot answer.
///
/// A quiet card of tappable rows (sparkle header, divider-separated rows with a
/// trailing arrow) so it reads differently from the pill-shaped
/// Ask Astrologer / Book Consultation actions above it. Mirrors the web chat.
class RelatedQueriesInline extends StatelessWidget {
  final List<String> queries;
  final bool loading;
  final bool enabled;
  final ValueChanged<String> onSelect;

  const RelatedQueriesInline({
    super.key,
    required this.queries,
    required this.loading,
    required this.onSelect,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);
    final Color accent = Platform.isAndroid ? mainColor : iosMainColor;
    final Color divider = blackColor.withValues(alpha: 0.05);

    final List<Widget> rows = loading
        ? List.generate(
            2,
            (_) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: CustomShimmer(
                  width: 200,
                  height: 14,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          )
        : queries
            .map((query) => _RelatedRow(
                  text: toBeginningOfSentenceCase(query) ?? '',
                  accent: accent,
                  fontSize: util.fontSize14,
                  enabled: enabled,
                  onTap: () => onSelect(query),
                ))
            .toList();

    return Padding(
      padding: EdgeInsets.only(top: util.height10, bottom: util.height10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: blackColor.withValues(alpha: 0.06)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, size: 14, color: accent),
                  const SizedBox(width: 6),
                  Text(
                    'Related questions'.tr,
                    style: TextStyle(
                      fontFamily: AppFont.get(FontType.semiBold),
                      fontSize: util.fontSize12,
                      color: blackColor.withValues(alpha: 0.45),
                    ),
                  ),
                ],
              ),
            ),
            for (int i = 0; i < rows.length; i++) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: divider),
              rows[i],
            ],
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}

class _RelatedRow extends StatelessWidget {
  final String text;
  final Color accent;
  final double fontSize;
  final bool enabled;
  final VoidCallback onTap;

  const _RelatedRow({
    required this.text,
    required this.accent,
    required this.fontSize,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        splashColor: accent.withValues(alpha: 0.08),
        highlightColor: accent.withValues(alpha: 0.06),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppFont.get(FontType.medium),
                    fontSize: fontSize,
                    height: 1.3,
                    color: blackColor.withValues(alpha: enabled ? 0.75 : 0.4),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: enabled ? accent : blackColor.withValues(alpha: 0.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
