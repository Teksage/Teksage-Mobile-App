import 'package:astro_prompt/Components/Dashboard/LoginDialog.dart';
import 'package:astro_prompt/Components/Dashboard/home_feature_tile.dart';
import 'package:astro_prompt/Screens/EventPlanner/event_planner_form_page.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/config/LocallySavedData/accessToken.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EventPlannerHomeBanner extends StatelessWidget {
  const EventPlannerHomeBanner({super.key});

  Future<void> _open(BuildContext context) async {
    final token = await getAccessToken();
    if (token.isEmpty) {
      if (!context.mounted) return;
      showDialog(
        context: context,
        barrierDismissible: true,
        barrierColor: Colors.black.withValues(alpha: 0.5),
        builder: (_) => const LoginPromptDialog(reDirectHome: false),
      );
      return;
    }
    Get.to(() => const EventPlannerFormPage());
  }

  @override
  Widget build(BuildContext context) {
    return HomeFeatureTile(
      title: 'Event Planner'.tr,
      subtitle: 'Plan Now'.tr,
      icon:
          const Icon(Icons.event_available_rounded, color: mainColor, size: 24),
      gradient: const [eventPlannerBannerTop, eventPlannerBannerBottom],
      borderColor: eventPlannerBannerBorder,
      onTap: () => _open(context),
    );
  }
}
