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
  final List<(String, String, NumerologyInputKind)> quickFills;
  final List<NumerologyHistoryItem> history;
  final VoidCallback onSubmit;
  final VoidCallback onClear;
  final VoidCallback onCancel;
  final ValueChanged<String> onChanged;
  final void Function(String value, NumerologyInputKind kind) onAnalyzeValue;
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
    required this.onAnalyzeValue,
    required this.onHistory,
  });

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);
    final hasText = controller.text.trim().isNotEmpty;
    final fills = quickFills.where((fill) => fill.$3 == kind).toList();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: NumerologyStyles.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Name, date of birth or number'.tr,
              style: NumerologyStyles.bold(util)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _radio(util, NumerologyInputKind.name, 'Name'.tr),
            _radio(util, NumerologyInputKind.dobNumber,
                'Date of birth or number'.tr),
          ]),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            enabled: !inFlight,
            maxLength: NumerologyConfig.maxLength,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.search,
            onChanged: onChanged,
            onSubmitted: (_) => onSubmit(),
            style: NumerologyStyles.bold(util, size: util.fontSize15),
            decoration: InputDecoration(
              counterText: '',
              hintText: NumerologyConfig.placeholders[kind],
              filled: true,
              fillColor: whiteColor,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              errorText: _issueText(),
              suffixIcon: _suffix(context),
            ),
          ),
          if (filterNotice)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                  "Only English letters (A–Z), digits (0–9), spaces, '.', '-' and '/' are supported."
                      .tr,
                  style: NumerologyStyles.label(util)
                      .copyWith(color: numerologyMixedText)),
            ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: ElevatedButton(
                onPressed: inFlight || !hasText ? null : onSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: mainColor,
                  minimumSize: const Size(0, 48),
                  elevation: 0,
                  shape: const StadiumBorder(),
                ),
                child: Text(inFlight ? 'Analyzing…'.tr : 'Analyze'.tr,
                    style: TextStyle(
                        fontFamily: AppFont.get(FontType.semiBold),
                        color: whiteColor)),
              ),
            ),
            if (inFlight && showCancel) ...[
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: onCancel,
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    shape: const StadiumBorder()),
                child: Text('Cancel'.tr),
              ),
            ],
          ]),
          if (fills.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final fill in fills)
                NumerologyStyles.pill(util,
                    label: fill.$1,
                    onTap: inFlight
                        ? null
                        : () => onAnalyzeValue(fill.$2, fill.$3)),
            ]),
          ],
          if (history.isNotEmpty) ...[
            const Divider(height: 20),
            Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Recent'.tr, style: NumerologyStyles.label(util)),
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
          icon: const Icon(Icons.calendar_month_rounded, color: mainColor),
          onPressed: inFlight ? null : () => _pickDate(context),
        ),
      if (showClear)
        IconButton(
          tooltip: 'Clear input'.tr,
          icon: const Icon(Icons.close_rounded),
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
        borderRadius: BorderRadius.circular(20),
        onTap: inFlight ? null : () => onKindChange(option),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? mainColor.withValues(alpha: 0.1) : whiteColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color:
                    selected ? mainColor : blackColor.withValues(alpha: 0.15)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 18,
                color:
                    selected ? mainColor : blackColor.withValues(alpha: 0.4)),
            const SizedBox(width: 6),
            Text(label,
                style: NumerologyStyles.bold(util, size: util.fontSize13)
                    .copyWith(
                        color: inFlight
                            ? blackColor.withValues(alpha: 0.4)
                            : null)),
          ]),
        ),
      ),
    );
  }
}
