import 'package:astro_prompt/Components/Home/family_nav_center_button.dart';
import 'package:astro_prompt/Controllers/family_profile_controller.dart';
import 'package:astro_prompt/Screens/Home/bottonNavController.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/imageConstant.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:astro_prompt/config/textConfig.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

/// Floating bottom tab bar — optional center profile switcher when family exists.
class AppFloatingBottomNav extends StatelessWidget {
  /// When true, tapping a tab pops back to the main shell first.
  final bool popToRootOnTap;

  const AppFloatingBottomNav({super.key, this.popToRootOnTap = false});

  void _onTap(int index) {
    if (popToRootOnTap && Get.routing.current != '/') {
      Get.until((route) => route.isFirst);
    }
    Get.find<BottomNavController>().changeIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);
    final controller = Get.find<BottomNavController>();
    if (!Get.isRegistered<FamilyProfileController>()) {
      Get.put(FamilyProfileController(), permanent: true);
    }
    final family = Get.find<FamilyProfileController>();
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return MediaQuery(
      data: MediaQuery.of(context).removeViewPadding(removeBottom: true),
      child: Padding(
        padding:
            EdgeInsets.only(bottom: bottomPadding > 0 ? bottomPadding : 20),
        child: Obx(() {
          final showSwitcher = family.hasFamily && !family.loading.value;
          if (!showSwitcher) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _pillNav(context, util, controller, withCenterGap: false),
            );
          }
          return SizedBox(
            height: util.responsiveHeight(0.0863) + 28,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 0,
                  child: _pillNav(
                    context,
                    util,
                    controller,
                    withCenterGap: true,
                  ),
                ),
                const Positioned(
                  bottom: 4,
                  child: FamilyNavCenterButton(),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _pillNav(
    BuildContext context,
    MyUtility util,
    BottomNavController controller, {
    required bool withCenterGap,
  }) {
    return SizedBox(
      height: util.responsiveHeight(0.0863),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: Material(
          color: whiteColor,
          child: Obx(() {
            final index = controller.currentIndex.value.clamp(0, 3);
            return Row(
              children: [
                Expanded(
                  child: _tab(
                    context,
                    util,
                    0,
                    'Home'.tr,
                    selectHome,
                    unSelectHome,
                    index,
                  ),
                ),
                Expanded(
                  child: _tab(
                    context,
                    util,
                    1,
                    PlatformTextConfig.panchang.tr,
                    selectPanchang,
                    unSelectPanchang,
                    index,
                  ),
                ),
                if (withCenterGap) const SizedBox(width: 64),
                Expanded(
                  child: _tab(
                    context,
                    util,
                    2,
                    PlatformTextConfig.horoscope.tr,
                    selectHoroscope,
                    unSelectHoroscope,
                    index,
                  ),
                ),
                Expanded(
                  child: _tab(
                    context,
                    util,
                    3,
                    'Settings'.tr,
                    selectSetting,
                    unSelectSetting,
                    index,
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _tab(
    BuildContext context,
    MyUtility util,
    int index,
    String label,
    String selectedIcon,
    String unselectedIcon,
    int current,
  ) {
    final selected = current == index;
    return InkWell(
      onTap: () => _onTap(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: SvgPicture.asset(
              selected ? selectedIcon : unselectedIcon,
              key: ValueKey('${label}_${selected ? 's' : 'u'}'),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppFont.get(FontType.semiBold),
              fontSize: util.fontSize11,
              height: util.lineHeight13_2 / util.fontSize11,
              color: selected ? mainColor : blackColor.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
