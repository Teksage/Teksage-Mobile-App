import 'package:astro_prompt/Components/Numerology/numerology_styles.dart';
import 'package:astro_prompt/Model/numerology_model.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:astro_prompt/config/numerology_config.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Input + Analyze. The parent calls the API only from [onSubmit] / quick-fill / history.
class NumerologyInputCard extends StatelessWidget {
  final TextEditingController controller;
  final NumerologyInputKind kind;
  final NumerologyDateIssue? issue;
  final ValueChanged<NumerologyInputKind> onKindChange;
  final ValueChanged<String> onPickDate;
  final bool inFlight;
  final bool showCancel;
  final bool filterNotice;

  /// (label, value, kind) — only fills the box; the user presses Analyze.
  final List<(String, String, NumerologyInputKind)> quickFills;
  final List<NumerologyHistoryItem> history;
  final VoidCallback onSubmit;
  final VoidCallback onClear;
  final VoidCallback onCancel;
  final ValueChanged<String> onChanged;
  final void Function(String value, NumerologyInputKind kind) onFillValue;
  final ValueChanged<NumerologyHistoryItem> onHistory;

  const NumerologyInputCard({
    super.key,
    required this.controller,
    required this.kind,
    required this.issue,
    required this.onKindChange,
    required this.onPickDate,
    required this.inFlight,
    required this.showCancel,
    required this.filterNotice,
    required this.quickFills,
    required this.history,
    required this.onSubmit,
    required this.onClear,
    required this.onCancel,
    required this.onChanged,
    required this.onFillValue,
    required this.onHistory,
  });

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);
    final fills = quickFills.where((fill) => fill.$3 == kind).toList();
    final issueText = _issueText();
    return Container(
      padding: NumerologyStyles.cardPadding,
      decoration: NumerologyStyles.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            NumerologyStyles.iconCircle(Icons.person_outline_rounded),
            const SizedBox(width: 12),
            Expanded(
              child: Text('Name, date of birth or number'.tr,
                  style: TextStyle(
                      fontFamily: AppFont.get(FontType.semiBold),
                      fontSize: util.fontSize15,
                      color: blackColor)),
            ),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            _radio(util, NumerologyInputKind.name, 'Name'.tr),
            const SizedBox(width: 8),
            Flexible(
              child: _radio(util, NumerologyInputKind.dobNumber,
                  'Date of birth or number'.tr),
            ),
          ]),
          const SizedBox(height: 16),
          _field(context, util),
          const SizedBox(height: 12),
          _actions(util),
          if (issueText != null) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(issueText,
                  style: TextStyle(
                      fontFamily: AppFont.get(FontType.semiBold),
                      fontSize: util.fontSize14,
                      color: numerologyInauspiciousText)),
            ),
          ],
          if (filterNotice) ...[
            const SizedBox(height: 16),
            Text(
                "Only English letters (A–Z), digits (0–9), spaces, '.', '-' and '/' are supported."
                    .tr,
                style: NumerologyStyles.label(util)
                    .copyWith(color: numerologyMixedText)),
          ],
          if (fills.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final fill in fills)
                NumerologyStyles.pill(util,
                    label: fill.$1,
                    onTap:
                        inFlight ? null : () => onFillValue(fill.$2, fill.$3)),
            ]),
          ],
          if (history.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(height: 1, color: numerologyBorder),
            const SizedBox(height: 16),
            Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.schedule_rounded,
                        size: 16, color: blackColor.withValues(alpha: 0.7)),
                    const SizedBox(width: 6),
                    Text('Recent'.tr,
                        style: NumerologyStyles.label(util).copyWith(
                            fontSize: util.fontSize13,
                            color: blackColor.withValues(alpha: 0.7))),
                  ]),
                  for (final item in history)
                    NumerologyStyles.pill(util,
                        label: '${item.input} (${item.result.compoundSum})',
                        onTap: inFlight ? null : () => onHistory(item)),
                ]),
          ],
        ],
      ),
    );
  }

  Widget _field(BuildContext context, MyUtility util) {
    OutlineInputBorder outline(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );
    final hasIssue = issue != null;
    return TextField(
      controller: controller,
      enabled: !inFlight,
      maxLength: NumerologyConfig.maxLength,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: (_) => onSubmit(),
      style: TextStyle(
          fontFamily: AppFont.get(FontType.semiBold),
          fontSize: util.fontSize16,
          color: blackColor),
      decoration: InputDecoration(
        counterText: '',
        hintText: NumerologyConfig.placeholders[kind],
        hintStyle: TextStyle(
            fontFamily: AppFont.get(FontType.semiBold),
            fontSize: util.fontSize16,
            color: blackColor.withValues(alpha: 0.35)),
        filled: true,
        fillColor: whiteColor,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: hasIssue
            ? outline(numerologyInauspiciousText, 1.5)
            : outline(numerologyBorder, 1),
        disabledBorder: outline(numerologyBorder, 1),
        focusedBorder: hasIssue
            ? outline(numerologyInauspiciousText, 2)
            : outline(mainColor, 1.5),
        suffixIcon: _suffix(context),
      ),
    );
  }

  Widget _actions(MyUtility util) {
    final hasText = controller.text.trim().isNotEmpty;
    return Row(children: [
      Expanded(
        child: ElevatedButton.icon(
          onPressed: inFlight || !hasText ? null : onSubmit,
          icon: const Icon(Icons.bar_chart_rounded, size: 18),
          label: Text(inFlight ? 'Analyzing…'.tr : 'Analyze'.tr,
              style: TextStyle(
                  fontFamily: AppFont.get(FontType.semiBold),
                  fontSize: util.fontSize16)),
          style: ElevatedButton.styleFrom(
            backgroundColor: mainColor,
            foregroundColor: whiteColor,
            disabledBackgroundColor: mainColor.withValues(alpha: 0.5),
            disabledForegroundColor: whiteColor,
            minimumSize: const Size(0, 48),
            elevation: 4,
            shadowColor: mainColor.withValues(alpha: 0.35),
            shape: const StadiumBorder(),
          ),
        ),
      ),
      if (inFlight && showCancel) ...[
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: onCancel,
          style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 48),
              side: const BorderSide(color: numerologyBorder),
              shape: const StadiumBorder()),
          child: Text('Cancel'.tr),
        ),
      ],
    ]);
  }

  String? _issueText() => switch (issue) {
        NumerologyDateIssue.month => 'Month must be between 1 and 12.'.tr,
        NumerologyDateIssue.day => 'Enter a valid day for that month.'.tr,
        null => null,
      };

  /// Calendar (date-of-birth box only) + clear button.
  Widget? _suffix(BuildContext context) {
    final showCalendar = kind == NumerologyInputKind.dobNumber;
    final showClear = controller.text.isNotEmpty && !inFlight;
    if (!showCalendar && !showClear) return null;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      if (showCalendar)
        IconButton(
          tooltip: 'Pick a date'.tr,
          icon: const Icon(Icons.calendar_today_outlined,
              color: mainColor, size: 20),
          onPressed: inFlight ? null : () => _pickDate(context),
        ),
      if (showClear)
        IconButton(
          tooltip: 'Clear input'.tr,
          icon: Icon(Icons.close_rounded,
              size: 20, color: blackColor.withValues(alpha: 0.5)),
          onPressed: onClear,
        ),
    ]);
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000).isAfter(now) ? now : DateTime(2000),
      firstDate: DateTime(NumerologyConfig.minYear),
      lastDate: now,
    );
    if (picked != null) onPickDate(NumerologyConfig.formatDisplayDate(picked));
  }

  Widget _radio(MyUtility util, NumerologyInputKind option, String label) {
    final selected = kind == option;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: inFlight ? null : () => onKindChange(option),
        child: Opacity(
          opacity: inFlight ? 0.5 : 1,
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? numerologyIconBg : whiteColor,
              borderRadius: BorderRadius.circular(999),
              border:
                  Border.all(color: selected ? mainColor : numerologyBorder),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: whiteColor,
                  border: Border.all(
                      color: selected ? mainColor : numerologyRadioOff,
                      width: 2),
                ),
                child: selected
                    ? Center(
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                              color: mainColor, shape: BoxShape.circle),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Flexible(
                  child: Text(label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontFamily: AppFont.get(FontType.semiBold),
                          fontSize: util.fontSize13,
                          color: selected
                              ? numerologyInk
                              : blackColor.withValues(alpha: 0.75)))),
            ]),
          ),
        ),
      ),
    );
  }
}
