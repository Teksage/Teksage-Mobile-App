import 'dart:convert';

import 'package:astro_prompt/Controllers/family_profile_controller.dart';
import 'package:astro_prompt/Model/AstrologerUserConsult/subscription_model.dart';
import 'package:astro_prompt/Services/RefreshToken/autoRefreshToken.dart';
import 'package:astro_prompt/config/LocallySavedData/activeCustomerId.dart';
import 'package:astro_prompt/config/api_endpoints.dart';
import 'package:get/get.dart';

Future<int?> resolveActiveRelatedProfileId() async {
  final fromMeta = await getActiveRelatedProfileId();
  if (fromMeta != null && fromMeta > 0) return fromMeta;
  final activeId = await getActiveCustomerId();
  if (activeId <= 0) return null;
  if (!Get.isRegistered<FamilyProfileController>()) return null;
  for (final member in Get.find<FamilyProfileController>().members) {
    if (member.customerId == activeId && member.id > 0) return member.id;
  }
  return null;
}

bool isOneMonthPlan(SubscriptionPlanModel plan) {
  return plan.durationValue == 1 &&
      plan.durationUnit.toLowerCase().startsWith('month');
}

/// Patch 1-month card prices for the active family chip (₹49/$2 when primary Premium).
Future<List<SubscriptionPlanModel>> applyFamilyMemberPlanPrices(
  List<SubscriptionPlanModel> plans,
  String currency,
) async {
  final relatedProfileId = await resolveActiveRelatedProfileId();
  if (relatedProfileId == null || relatedProfileId <= 0) return plans;

  final monthly = plans.where(isOneMonthPlan).toList();
  if (monthly.isEmpty) return plans;

  final patched = <int, SubscriptionPlanModel>{};
  for (final plan in monthly) {
    try {
      final response = await APIRequest.postRequest(
        ApiEndpoint.pricingQuote,
        {
          'kind': 'plan',
          'item_id': plan.planId,
          'currency': currency,
          'related_profile_id': relatedProfileId,
        },
      );
      if (response.statusCode != 200) continue;
      final data = jsonDecode(response.body);
      final base = (data['base'] as num?)?.toDouble();
      if (base == null || base <= 0) continue;
      // Use the server quote as-is: GST is on the member price, and the
      // total includes it (e.g. 49 + 4.41 + 4.41 = 57.82). Never keep the
      // catalog plan's GST amounts, which were worked out on the full price.
      final cgst = (data['cgst'] as num?)?.toDouble() ?? 0;
      final sgst = (data['sgst'] as num?)?.toDouble() ?? 0;
      final total = (data['total'] as num?)?.toDouble() ?? (base + cgst + sgst);
      patched[plan.planId] = currency == 'INR'
          ? plan.copyWith(
              localPlanPrice: base,
              localTotalAmount: total,
              cgstAmount: cgst,
              sgstAmount: sgst,
            )
          : plan.copyWith(foreignPlanPrice: base, foreignTotalAmount: total);
    } catch (_) {
      // Keep catalog price if quote fails.
    }
  }

  if (patched.isEmpty) return plans;
  return plans.map((p) => patched[p.planId] ?? p).toList();
}
