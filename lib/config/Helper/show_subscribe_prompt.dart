import 'package:astro_prompt/Components/Dashboard/subscribeDialog.dart';
import 'package:astro_prompt/config/Helper/pricing_currency.dart';
import 'package:astro_prompt/config/Helper/profile_currency.dart';
import 'package:flutter/material.dart';

/// Always resolves GPS / location on the **current page first**, then opens
/// the premium dialog. Permission UI and the location toast stay visible —
/// never under the modal blur.
///
/// If GPS fails/times out, still open the dialog with a profile/INR fallback
/// so Yearly / Life / Event Planner do not appear to do nothing.
Future<void> showSubscribePromptDialog(
  BuildContext context, {
  bool reDirectHome = false,
  String? planStatus,
  String? currency,
  Color? barrierColor,
  bool barrierDismissible = true,
}) async {
  final resolved = await PricingCurrency.ensure(
    context,
    preferred: currency,
  );
  if (!context.mounted) return;

  var pricingCurrency = (resolved ?? '').trim();
  if (pricingCurrency.isEmpty) {
    pricingCurrency = await ProfileCurrency.resolve();
    if (pricingCurrency.trim().isEmpty) pricingCurrency = 'INR';
  }

  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor ?? Colors.black.withValues(alpha: 0.5),
    builder: (_) => SubscribePromptDialog(
      reDirectHome: reDirectHome,
      planStatus: planStatus,
      currency: pricingCurrency,
    ),
  );
}
