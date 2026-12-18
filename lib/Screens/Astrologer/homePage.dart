import 'package:astro_prompt/Components/Astrologer/dashBoardCard.dart';
import 'package:astro_prompt/Components/Astrologer/slotStatusCard.dart';
import 'package:astro_prompt/Model/AstrologerUserConsult/astro_user_events_model.dart';
import 'package:astro_prompt/Model/AstrologerUserConsult/slot_model.dart';
import 'package:astro_prompt/Screens/Astrologer/myAvailabilityPage.dart';
import 'package:astro_prompt/Services/Astrologer-user/slotService.dart';
import 'package:astro_prompt/Screens/Home/bottomNavigation.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/imageConstant.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';

class AstrologerHomePage extends StatefulWidget {
  final List<AstroConsultationEventModel> eventData;
  const AstrologerHomePage({super.key, required this.eventData});

  @override
  State<AstrologerHomePage> createState() => _AstrologerHomePageState();
}

class _AstrologerHomePageState extends State<AstrologerHomePage> {
  AstrologerSlotSummary? _slotSummary;

  @override
  void initState() {
    super.initState();
    _loadSlotSummary();
  }

  Future<void> _loadSlotSummary() async {
    final summary = await SlotService().fetchSlotSummary();
    if (!mounted) return;
    setState(() => _slotSummary = summary);
  }

  Future<void> _openAvailability() async {
    await Get.to(() => MyAvailabilityPage());
    _loadSlotSummary();
  }

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Future.microtask(() {
            Get.offAllNamed('/home');
          });
        }
      },
      child: Scaffold(
        backgroundColor: whiteColor,
        body: Stack(
          children: [
            Positioned.fill(
                child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(
                        width: util.width,
                        child: Image.asset(astrologerHomeImage)),
                    SizedBox(
                      height: util.height30,
                    ),
                    SizedBox(
                      width: util.width,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SvgPicture.asset(astroHomeDashLine),
                          Text(
                            'You logged in as Astrologer'.tr,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontFamily: AppFont.get(FontType.medium),
                                fontSize: util.fontSize14,
                                height: 1.0,
                                color: blackColor.withValues(alpha: 0.5)),
                          ),
                          SvgPicture.asset(astroHomeDashLine),
                        ],
                      ),
                    ),
                    if (_slotSummary != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                        child: SlotStatusCard(
                          summary: _slotSummary!,
                          onManage: _openAvailability,
                        ),
                      ),
                    SizedBox(
                      height: _slotSummary != null ? 24 : 40,
                    ),
                    Container(
                      padding: EdgeInsets.fromLTRB(20, 0, 20, 32),
                      child: DashboardCards(
                        eventData: widget.eventData,
                        onAvailabilityClosed: _loadSlotSummary,
                      ),
                    )
                  ],
                ),
                )),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: AnimatedOpacity(
                duration: Duration(milliseconds: 300),
                opacity: 1.0,
                child: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  title: Text("Astrologer Consultation".tr,
                      style: TextStyle(
                          color: whiteColor,
                          fontSize: util.fontSize20,
                          fontFamily: AppFont.get(FontType.bold),
                          height: 1.0)),
                  leading: SizedBox(
                    width: util.responsiveWidth(0.08),
                    height: util.responsiveHeight(0.037),
                    child: IconButton(
                      icon: SvgPicture.asset(appBackButton,
                          width: util.width20, height: util.height20),
                      onPressed: () {
                        Get.to(() => BottomNavigationScreen());
                      },
                    ),
                  ),
                  centerTitle: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
