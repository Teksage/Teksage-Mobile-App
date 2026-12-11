import 'dart:async';
import 'dart:math' as math;

import 'package:astro_prompt/Controllers/family_profile_controller.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Semi-circle profile picker anchored above the center nav button.
Future<void> showFamilyProfileArcMenu(
  BuildContext context, {
  required LayerLink link,
}) async {
  final ctrl = Get.find<FamilyProfileController>();
  if (!ctrl.hasFamily) return;

  final overlay = Overlay.of(context);
  final done = Completer<void>();
  late OverlayEntry entry;

  void close() {
    if (done.isCompleted) return;
    entry.remove();
    done.complete();
  }

  final items = <_ArcItem>[
    _ArcItem(
      label: 'Primary'.tr,
      initials: ctrl.primaryInitials.value,
      selected: ctrl.activeId.value == 0,
      badge: 0,
      onTap: () {
        close();
        ctrl.select(0);
      },
    ),
    ...ctrl.members.map((m) {
      final cid = m.customerId ?? 0;
      final label = m.firstName.isNotEmpty ? m.firstName : m.displayName;
      final initials =
          '${m.firstName.isNotEmpty ? m.firstName[0] : '?'}${m.lastName.isNotEmpty ? m.lastName[0] : ''}'
              .toUpperCase();
      return _ArcItem(
        label: label,
        initials: initials,
        selected: ctrl.activeId.value == cid && cid > 0,
        badge: m.pendingAnswersCount,
        onTap: () {
          close();
          ctrl.select(cid, member: m);
        },
      );
    }),
  ];

  entry = OverlayEntry(
    builder: (ctx) {
      return Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: close,
              child: AnimatedOpacity(
                opacity: 1,
                duration: const Duration(milliseconds: 180),
                child: const ColoredBox(color: Color(0x40000000)),
              ),
            ),
          ),
          CompositedTransformFollower(
            link: link,
            showWhenUnlinked: false,
            targetAnchor: Alignment.topCenter,
            followerAnchor: Alignment.bottomCenter,
            offset: const Offset(0, -6),
            child: _SemiCircleMenu(items: items),
          ),
        ],
      );
    },
  );

  overlay.insert(entry);
  return done.future;
}

class _ArcItem {
  final String label;
  final String initials;
  final bool selected;
  final int badge;
  final VoidCallback onTap;

  const _ArcItem({
    required this.label,
    required this.initials,
    required this.selected,
    required this.badge,
    required this.onTap,
  });
}

class _SemiCircleMenu extends StatefulWidget {
  final List<_ArcItem> items;

  const _SemiCircleMenu({required this.items});

  @override
  State<_SemiCircleMenu> createState() => _SemiCircleMenuState();
}

class _SemiCircleMenuState extends State<_SemiCircleMenu>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..forward();
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Wider disk + wider fan so adjacent chips keep clear gaps.
    const diameter = 320.0;
    const radius = diameter / 2;
    const startAngle = math.pi * 0.88; // ~158°
    const sweep = math.pi * 0.76; // ~137° fan
    final count = widget.items.length;
    // Leave room for avatar + label inside the white disk.
    const orbit = radius - 62;

    return FadeTransition(
      opacity: CurvedAnimation(parent: _enter, curve: Curves.easeOut),
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.82, end: 1).animate(
          CurvedAnimation(parent: _enter, curve: Curves.easeOutBack),
        ),
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: diameter,
          height: radius + 18,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: CustomPaint(
                  size: const Size(diameter, radius + 12),
                  painter: _SemiCirclePainter(),
                ),
              ),
              Positioned(
                top: 18,
                left: 0,
                right: 0,
                child:                 Text(
                  'Switch profile'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppFont.get(FontType.semiBold),
                    fontSize: 11,
                    decoration: TextDecoration.none,
                    color: blackColor.withValues(alpha: 0.45),
                  ),
                ),
              ),
              ...List.generate(count, (i) {
                final t = count == 1 ? 0.5 : i / (count - 1);
                final angle = startAngle - (t * sweep);
                final cx = radius + orbit * math.cos(angle);
                final cy = radius - orbit * math.sin(angle);
                return Positioned(
                  left: cx - 30,
                  top: cy - 34,
                  child: _ArcBubble(
                    item: widget.items[i],
                    delay: i * 0.04,
                    animation: _enter,
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArcBubble extends StatelessWidget {
  final _ArcItem item;
  final double delay;
  final Animation<double> animation;

  const _ArcBubble({
    required this.item,
    required this.delay,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Interval(
        delay.clamp(0.0, 0.7),
        1.0,
        curve: Curves.easeOutBack,
      ),
    );

    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.6, end: 1).animate(curved),
        child: GestureDetector(
          onTap: item.onTap,
          behavior: HitTestBehavior.opaque,
          child: SizedBox(
            width: 60,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: item.selected
                            ? const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xff2BD11A), mainColor],
                              )
                            : null,
                        color: item.selected ? null : whiteColor,
                        border: Border.all(
                          color: item.selected
                              ? mainColor
                              : blackColor.withValues(alpha: 0.1),
                          width: item.selected ? 2.5 : 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: item.selected
                                ? mainColor.withValues(alpha: 0.28)
                                : blackColor.withValues(alpha: 0.1),
                            blurRadius: item.selected ? 12 : 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        item.initials,
                        style: TextStyle(
                          fontFamily: AppFont.get(FontType.bold),
                          fontSize: 13,
                          decoration: TextDecoration.none,
                          color: item.selected ? whiteColor : blackColor,
                        ),
                      ),
                    ),
                    if (item.selected)
                      Positioned(
                        right: -1,
                        bottom: -1,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: whiteColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: mainColor, width: 1.5),
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 11,
                            color: mainColor,
                          ),
                        ),
                      ),
                    if (item.badge > 0)
                      Positioned(
                        top: -3,
                        right: -3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: errorColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.badge > 9 ? '9+' : '${item.badge}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppFont.get(FontType.semiBold),
                    fontSize: 10,
                    height: 1.1,
                    decoration: TextDecoration.none,
                    decorationColor: Colors.transparent,
                    color: item.selected
                        ? mainColor
                        : blackColor.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SemiCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final rect = Rect.fromLTWH(0, 0, w, w);

    final path = Path()
      ..moveTo(0, w / 2)
      ..arcTo(rect, math.pi, math.pi, false)
      ..close();

    // Soft lift shadow.
    canvas.drawShadow(path, blackColor.withValues(alpha: 0.22), 16, true);

    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          whiteColor,
          homeScreenMint.withValues(alpha: 0.55),
        ],
      ).createShader(rect);
    canvas.drawPath(path, fill);

    canvas.drawPath(
      path,
      Paint()
        ..color = mainColor.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Inner highlight ring.
    final inset = rect.deflate(10);
    final inner = Path()
      ..moveTo(inset.left, inset.center.dy)
      ..arcTo(inset, math.pi, math.pi, false);
    canvas.drawPath(
      inner,
      Paint()
        ..color = whiteColor.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Pointer notch toward the FAB.
    final tipX = w / 2;
    final tipY = w / 2 + 10;
    final pointer = Path()
      ..moveTo(tipX - 10, w / 2 - 1)
      ..lineTo(tipX, tipY)
      ..lineTo(tipX + 10, w / 2 - 1)
      ..close();
    canvas.drawPath(
      pointer,
      Paint()..color = homeScreenMint.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
