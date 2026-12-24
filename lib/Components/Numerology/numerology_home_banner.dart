import 'package:astro_prompt/Components/Dashboard/LoginDialog.dart';
import 'package:astro_prompt/Screens/Numerology/numerology_page.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:astro_prompt/config/LocallySavedData/accessToken.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NumerologyHomeBanner extends StatelessWidget {
  const NumerologyHomeBanner({super.key});

  Future<void> _open(BuildContext context) async {
    final token = await getAccessToken();
    if (token.isEmpty) {
      if (!context.mounted) return;
      showDialog(
        context: context,
        barrierColor: Colors.black.withValues(alpha: 0.5),
        builder: (_) => const LoginPromptDialog(reDirectHome: false),
      );
      return;
    }
    Get.to(() => const NumerologyPage());
  }

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);
    return GestureDetector(
      onTap: () => _open(context),
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(top: util.responsiveHeight(0.012)),
        padding: EdgeInsets.symmetric(
          horizontal: util.width20,
          vertical: util.responsiveHeight(0.018),
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(util.width20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [eventPlannerBannerTop, eventPlannerBannerBottom],
          ),
          border: Border.all(color: eventPlannerBannerBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Numerology'.tr,
                      style: TextStyle(
                          fontFamily: AppFont.get(FontType.bold),
                          fontSize: util.fontSize14,
                          color: blackColor)),
                  const SizedBox(height: 4),
                  Text('Check your name number'.tr,
                      style: TextStyle(
                          fontFamily: AppFont.get(FontType.semiBold),
                          fontSize: util.fontSize12,
                          color: blackColor.withValues(alpha: 0.5))),
                ],
              ),
            ),
            const Icon(Icons.pin_rounded, color: mainColor, size: 32),
          ],
        ),
      ),
    );
  }
}
