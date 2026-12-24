import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:flutter/material.dart';

/// Half-width home tile — Event Planner and Numerology share one row.
class HomeFeatureTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget icon;
  final List<Color> gradient;
  final Color borderColor;
  final bool dark;

  /// Soft rings behind the content, like the Daily Prediction card.
  final bool decorated;
  final VoidCallback onTap;

  const HomeFeatureTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.borderColor,
    required this.onTap,
    this.dark = false,
    this.decorated = false,
  });

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);
    final ink = dark ? whiteColor : blackColor;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 136,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: gradient.last.withValues(alpha: dark ? 0.35 : 0.12),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            if (decorated) ...[
              _ring(right: -34, top: -34, size: 110, alpha: 0.12),
              _ring(right: -18, bottom: -46, size: 96, alpha: 0.08),
            ],
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: whiteColor,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: icon,
                      ),
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ink.withValues(alpha: dark ? 0.2 : 0.06),
                        ),
                        child: Icon(Icons.arrow_forward_rounded,
                            size: 16, color: dark ? whiteColor : mainColor),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontFamily: AppFont.get(FontType.bold),
                          fontSize: util.fontSize14,
                          color: ink)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontFamily: AppFont.get(FontType.semiBold),
                          fontSize: util.fontSize12,
                          height: 1.25,
                          color: ink.withValues(alpha: dark ? 0.85 : 0.5))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ring({
    double? right,
    double? top,
    double? bottom,
    required double size,
    required double alpha,
  }) {
    return Positioned(
      right: right,
      top: top,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: whiteColor.withValues(alpha: alpha),
        ),
      ),
    );
  }
}
