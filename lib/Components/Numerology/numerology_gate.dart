import 'package:astro_prompt/Components/Dashboard/LoginDialog.dart';
import 'package:astro_prompt/Components/EventPlanner/event_planner_header.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:astro_prompt/config/Helper/show_subscribe_prompt.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Login / premium gate card for the Numerology screen (same style as Event Planner).
class NumerologyGate extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String cta;
  final VoidCallback onTap;
  final Color? iconColor;

  const NumerologyGate({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.cta,
    required this.onTap,
    this.iconColor,
  });

  static Widget login(BuildContext context) => NumerologyGate(
        icon: Icons.lock_outline_rounded,
        title: 'Sign in to use Numerology'.tr,
        description: 'Use your email or mobile OTP on the login screen.'.tr,
        cta: 'Go to login'.tr,
        onTap: () => showDialog(
          context: context,
          barrierColor: Colors.black.withValues(alpha: 0.5),
          builder: (_) => const LoginPromptDialog(reDirectHome: false),
        ),
      );

  static Widget premium(BuildContext context) => NumerologyGate(
        icon: Icons.workspace_premium_rounded,
        title: 'Numerology is a premium feature'.tr,
        description:
            'Subscribe to unlock Chaldean numerology readings for names, dates and numbers.'.tr,
        cta: 'Upgrade Now'.tr,
        onTap: () => showSubscribePromptDialog(context, reDirectHome: true),
        iconColor: const Color(0xffF9A825),
      );

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);
    final color = iconColor ?? mainColor;
    return Column(
      children: [
        EventPlannerHeader(title: 'Numerology'.tr),
        Expanded(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(util.width20),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 360),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: whiteColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
                      child: Icon(icon, color: color, size: 28),
                    ),
                    const SizedBox(height: 16),
                    Text(title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: AppFont.get(FontType.bold), fontSize: util.fontSize18)),
                    const SizedBox(height: 8),
                    Text(description,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: util.fontSize14,
                            color: blackColor.withValues(alpha: 0.65),
                            height: 1.45)),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: onTap,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: mainColor,
                        minimumSize: const Size(double.infinity, 48),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                      child: Text(cta,
                          style: TextStyle(
                              fontFamily: AppFont.get(FontType.semiBold), color: whiteColor)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
