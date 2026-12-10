import 'dart:io';

import 'package:astro_prompt/Utility/snackBarHelper.dart';
import 'package:astro_prompt/config/Helper/profile_currency.dart';
import 'package:astro_prompt/config/currency.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

/// Resolves INR/USD for **any** paid flow (subscription, consultation, Ask,
/// Marathon, etc.).
///
/// Android always uses GPS country so amounts stay correct from every entry
/// point. iOS keeps profile-based currency.
class PricingCurrency {
  static const deniedMessage =
      'Please enable location permission to access this feature.';

  /// Session cache so repeat opens skip another GPS round-trip.
  static String? _sessionCurrency;

  static String? get session => _sessionCurrency;

  static void remember(String currency) {
    final trimmed = currency.trim();
    if (trimmed.isNotEmpty) _sessionCurrency = trimmed;
  }

  /// True when Android already has location permission (or iOS / cached).
  /// Fast check — does **not** wait for GPS fix.
  static Future<bool> hasUsableLocationPermission() async {
    if (!Platform.isAndroid) return true;
    if (_sessionCurrency != null && _sessionCurrency!.isNotEmpty) return true;
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  /// Returns `INR` / `USD`, or `null` when Android GPS was denied.
  ///
  /// Pass [preferred] only when it was already resolved via GPS in this
  /// session — never pass a profile-guessed currency.
  static Future<String?> ensure(
    BuildContext context, {
    String? preferred,
    bool showDeniedMessage = true,
    String? deniedSnackMessage,
  }) async {
    final passed = preferred?.trim() ?? '';
    if (passed.isNotEmpty) {
      remember(passed);
      return passed;
    }

    if (_sessionCurrency != null && _sessionCurrency!.isNotEmpty) {
      return _sessionCurrency;
    }

    if (!context.mounted) return null;

    if (Platform.isIOS) {
      final ios = await ProfileCurrency.resolve();
      if (ios.isNotEmpty) remember(ios);
      return ios;
    }

    final gpsCurrency = await CurrencyService().getCurrency(context);
    if (gpsCurrency != null && gpsCurrency.isNotEmpty) {
      remember(gpsCurrency);
      return gpsCurrency;
    }

    if (showDeniedMessage && context.mounted) {
      showErrorSnackBar(
        context,
        deniedSnackMessage ?? deniedMessage.tr,
      );
    }
    return null;
  }
}

/// Back-compat alias used by subscription screens.
typedef SubscriptionCurrency = PricingCurrency;
