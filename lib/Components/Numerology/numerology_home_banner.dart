import 'package:astro_prompt/Components/Dashboard/LoginDialog.dart';
import 'package:astro_prompt/Components/Dashboard/home_feature_tile.dart';
import 'package:astro_prompt/Screens/Numerology/numerology_page.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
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
    return HomeFeatureTile(
      title: 'Numerology'.tr,
      subtitle: 'Check your name number'.tr,
      icon: Text('123',
          style: TextStyle(
              fontFamily: AppFont.get(FontType.extraBold),
              fontSize: 13,
              color: numerologyInk)),
      gradient: const [mainColor, numerologyInk],
      borderColor: numerologyInk,
      dark: true,
      decorated: true,
      onTap: () => _open(context),
    );
  }
}
