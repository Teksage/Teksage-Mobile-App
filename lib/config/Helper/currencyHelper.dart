import 'dart:io';

import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/customLoader.dart';
import 'package:astro_prompt/config/Helper/pricing_currency.dart';
import 'package:flutter/material.dart';

class CurrencyHelper {
  /// Resolves currency for paid flows. Android always uses GPS (does not trust
  /// a stale in-memory / profile guess). iOS may reuse [currentCurrency].
  static Future<void> fetchCurrencyIfNeeded({
    Color? loaderColor,
    required BuildContext context,
    required String currentCurrency,
    required void Function(String newCurrency) onCurrencyFetched,
    String? deniedSnackMessage,
  }) async {
    CustomLoader.show(context, loaderColor: loaderColor ?? mainColor);
    try {
      final resolved = await PricingCurrency.ensure(
        context,
        preferred: Platform.isIOS && currentCurrency.trim().isNotEmpty
            ? currentCurrency
            : null,
        showDeniedMessage: false,
        deniedSnackMessage: deniedSnackMessage,
      );
      onCurrencyFetched(resolved ?? '');
    } finally {
      if (context.mounted) {
        CustomLoader.hide();
      }
    }
  }
}
