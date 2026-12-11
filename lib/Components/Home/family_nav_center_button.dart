import 'package:astro_prompt/Components/Home/family_profile_arc_menu.dart';
import 'package:astro_prompt/Controllers/family_profile_controller.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Elevated center bottom-nav control — spins, then opens a semi-circle menu.
class FamilyNavCenterButton extends StatefulWidget {
  const FamilyNavCenterButton({super.key});

  @override
  State<FamilyNavCenterButton> createState() => _FamilyNavCenterButtonState();
}

class _FamilyNavCenterButtonState extends State<FamilyNavCenterButton>
    with SingleTickerProviderStateMixin {
  final LayerLink _link = LayerLink();
  late final AnimationController _spin;
  bool _menuOpen = false;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  Future<void> _onTap() async {
    final ctrl = Get.find<FamilyProfileController>();
    // Unstick after a previous profile switch / navigation.
    if (ctrl.switching.value) ctrl.switching.value = false;
    if (_menuOpen) return;

    _menuOpen = true;
    _spin.forward(from: 0);
    try {
      await showFamilyProfileArcMenu(context, link: _link);
    } finally {
      if (mounted) _menuOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<FamilyProfileController>();

    return CompositedTransformTarget(
      link: _link,
      child: Obx(() {
        final label = ctrl.activeLabel;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: _onTap,
              behavior: HitTestBehavior.opaque,
              child: RotationTransition(
                turns: Tween<double>(begin: 0, end: 1).animate(
                  CurvedAnimation(parent: _spin, curve: Curves.easeOutCubic),
                ),
                child: Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: mainColor,
                    boxShadow: [
                      BoxShadow(
                        color: mainColor.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                    border: Border.all(color: whiteColor, width: 3),
                  ),
                  child: Text(
                    ctrl.activeInitials,
                    style: TextStyle(
                      fontFamily: AppFont.get(FontType.bold),
                      fontSize: 15,
                      decoration: TextDecoration.none,
                      color: whiteColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 72),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppFont.get(FontType.semiBold),
                  fontSize: 11,
                  decoration: TextDecoration.none,
                  decorationColor: Colors.transparent,
                  color: mainColor,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
