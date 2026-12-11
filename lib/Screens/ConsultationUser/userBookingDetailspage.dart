import 'package:astro_prompt/Components/Common/dashedContianer.dart';
import 'package:astro_prompt/Components/Common/dashedLine.dart';
import 'package:astro_prompt/Components/Consultation-User/timeConversion.dart';
import 'package:astro_prompt/Model/AstrologerUserConsult/coupon_model.dart';
import 'package:astro_prompt/Model/user_model.dart';
import 'package:astro_prompt/Screens/ConsultationUser/userBookingSummary.dart';
import 'package:astro_prompt/config/consultation_navigation.dart';
import 'package:astro_prompt/Services/Analytics/facebookAppEventsService.dart';
import 'package:astro_prompt/Services/Astrologer-user/paymentService.dart';
import 'package:astro_prompt/Services/Astrologer-user/userAstrologer.dart';
import 'package:astro_prompt/Services/PartnerService/partnerDiscountHelpers.dart';
import 'package:astro_prompt/Services/PartnerService/partnerReferralService.dart';
import 'package:astro_prompt/Services/ProfileService/profileService.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/customLoader.dart';
import 'package:astro_prompt/Utility/imageConstant.dart';
import 'package:astro_prompt/Utility/snackBarHelper.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:astro_prompt/config/textConfig.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:astro_prompt/config/LocallySavedData/activeCustomerId.dart';
import 'package:astro_prompt/Services/Family/family_service.dart';

class UserBookingDetailsPage extends StatefulWidget {
  final List<String> selectedCategories;
  final List<String> selectedLanguages;
  final String astrologerFirstName;
  final String astrologerLastName;
  final String bookingDate;
  final String bookingTime;
  final double consultingFee;
  final String profileImage;
  final int astrologerId;
  final String currency;
  const UserBookingDetailsPage(
      {super.key,
      required this.selectedCategories,
      required this.selectedLanguages,
      required this.bookingDate,
      required this.bookingTime,
      required this.consultingFee,
      required this.profileImage,
      required this.astrologerId,
      required this.astrologerFirstName,
      required this.astrologerLastName,
      required this.currency});

  @override
  State<UserBookingDetailsPage> createState() => _UserBookingDetailsPageState();
}

class _UserBookingDetailsPageState extends State<UserBookingDetailsPage> {
  bool canShareHoroscope = false;
  bool showShareError = false;
  bool useAccountInviteEmail = true;
  final TextEditingController inviteEmailController = TextEditingController();
  ProfileService profileService = ProfileService();
  AstrologerConsultationService consultationService =
      AstrologerConsultationService();
  PaymentService paymentService = PaymentService();
  late Razorpay _razorpay;

  String mobileNumber = '';
  String email = '';
  String dob = '';
  String tob = '';
  String pob = '';
  String rasi = '';
  String nakshatram = '';
  double cgst = 0.0;
  double sgst = 0.0;
  double totalAmount = 0.0;
  String couponId = '';
  late double originalConsultingFee = 0;
  late double originalCgst = 0;
  late double originalSgst = 0;
  late double originalTotalAmount = 0;
  double fee = 0.0;
  double discountAmount = 0.0;
  double displayPlanFee = 0.0;
  bool referralLocked = false;
  CouponModel? referralPricing;
  bool isLoading = false;

  String convertDateFormat(String dateStr) {
    DateTime date = DateTime.parse(dateStr);
    String formattedDate = DateFormat('dd MMMM yyyy').format(date);
    return formattedDate;
  }

  String convertTimeFormat(String timeStr) {
    DateTime time = DateFormat("HH:mm:ss").parse(timeStr);
    String formattedTime = DateFormat("hh:mm:ss a").format(time);
    return formattedTime;
  }

  /// Who this consultation is for (multi-profile): the active chip's name and,
  /// for a family member, their relationship to the account holder.
  String bookingForName = '';
  String bookingForRelation = '';

  Future<void> _loadBookingFor() async {
    final relatedId = await getActiveRelatedProfileId();
    final active = await getActiveProfileName();
    var name = '${active.firstName} ${active.lastName}'.trim();
    var relation = relatedId == null ? 'Self'.tr : '';
    if (relatedId != null) {
      try {
        final members = await FamilyService().listMembers();
        for (final m in members) {
          if (m.id == relatedId) {
            final full = '${m.firstName} ${m.lastName}'.trim();
            if (full.isNotEmpty) name = full;
            final r = m.relationship.trim();
            relation = r.isEmpty
                ? ''
                : (r[0].toUpperCase() + r.substring(1)).tr;
            break;
          }
        }
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      bookingForName = name;
      bookingForRelation = relation;
    });
  }

  @override
  void initState() {
    super.initState();
    fee = widget.consultingFee;
    if (widget.currency == 'INR') {
      cgst = fee * 0.09;
      sgst = fee * 0.09;
      totalAmount = fee + cgst + sgst;
    } else {
      cgst = 0;
      sgst = 0;
      totalAmount = fee;
    }
    originalConsultingFee = fee;
    originalCgst = cgst;
    originalSgst = sgst;
    originalTotalAmount = totalAmount;
    displayPlanFee = fee;
    fetchProfileData();
    _loadBookingFor();
    _loadPartnerDiscount();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    inviteEmailController.dispose();
    _razorpay.clear();
    super.dispose();
  }

  void fetchProfileData() async {
    UserProfile? profileData = await profileService.fetchUserProfile();
    if (profileData != null) {
      fee = widget.consultingFee;
      if (widget.currency == 'INR') {
        cgst = fee * 0.09;
        sgst = fee * 0.09;
        totalAmount = fee + cgst + sgst;
      } else {
        cgst = 0;
        sgst = 0;
        totalAmount = fee;
      }

      // Save original values
      originalConsultingFee = fee;
      originalCgst = cgst;
      originalSgst = sgst;
      originalTotalAmount = totalAmount;
      displayPlanFee = fee;

      setState(() {
        mobileNumber = profileData.mobileNumber;
        email = profileData.email;
        dob = convertDateFormat(profileData.dateOfBirth);
        tob = convertTimeFormat(profileData.timeOfBirth);
        pob = profileData.birthLocation;
        rasi = profileData.rashi;
        nakshatram = profileData.nakshatra;
      });

      final profilePct = profileData.partnerDiscount?.consultPctForCheckout(
              fee: widget.consultingFee, currency: widget.currency) ??
          0;
      if (profilePct > 0 && !referralLocked) {
        _applyPartnerPct(profilePct);
      }
    } else {
      print("Profile data is null. Unable to update UI.");
    }
  }

  Future<void> _loadPartnerDiscount() async {
    try {
      final discount = await PartnerReferralService.fetchMyDiscount();
      final pct = discount.consultPctForCheckout(
          fee: widget.consultingFee, currency: widget.currency);
      if (pct > 0 && mounted) {
        _applyPartnerPct(pct);
      }
    } catch (_) {}
  }

  void _applyPartnerPct(double pct) {
    final pricing = partnerPricingFromFee(
      fee: widget.consultingFee,
      currency: widget.currency,
      partnerPct: pct,
    );
    setState(() {
      referralLocked = true;
      referralPricing = pricing;
      discountAmount = pricing.discount;
      displayPlanFee = pricing.planPrice;
      fee = pricing.discountedPrice;
      cgst = pricing.cgstAmount;
      sgst = pricing.sgstAmount;
      totalAmount = pricing.finalPrice;
      couponId = '';
    });
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    CustomLoader.show(context, loaderColor: astroUserConsultBG);
    try {
      final result = await paymentService.consultationVerifyPayment(
        orderId: response.orderId!,
        paymentId: response.paymentId!,
        signature: response.signature!,
      );
      if (!mounted) return;
      if (result != null && result.status == 'success') {
        await FacebookAppEventsService.instance.logPurchase(
          amount: totalAmount,
          currency: widget.currency,
          contentId: widget.astrologerId.toString(),
          contentType: 'consultation',
        );
        await FacebookAppEventsService.instance.logSchedule();
        showSuccessSnackBar(context, 'Payment successful!');
        Get.to(() => UserConsultationSummary(
              bookingSummary: result,
              profilePicture: widget.profileImage,
              firstName: widget.astrologerFirstName,
              lastName: widget.astrologerLastName,
              currency: widget.currency,
              fallbackConsultationFee: totalAmount,
            ));
      } else {
        showErrorSnackBar(
            context, 'Payment verification failed. Please try again.');
      }
    } catch (e) {
      if (mounted) {
        showErrorSnackBar(
            context, 'Payment verification failed. Please try again.');
      }
    } finally {
      CustomLoader.hide();
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    showErrorSnackBar(context, 'Payment failed. Please try again.');
    openConsultationAstrologerListing(context, replaceStack: true);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    print('External Wallet selected: ${response.walletName}');
  }

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);
    final profileImage = widget.profileImage;
    final isAssetImage = profileImage.startsWith('assets/');
    bool isINR = widget.currency == 'INR';

    return Scaffold(
      backgroundColor: whiteColor,
      appBar: AppBar(
        backgroundColor: whiteColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: SvgPicture.asset(appBackButton,
              colorFilter: ColorFilter.mode(Colors.black, BlendMode.srcIn)),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text('Booking Details'.tr,
            style: TextStyle(
                color: blackColor,
                fontSize: util.fontSize20,
                fontFamily: AppFont.get(FontType.bold),
                height: 1.0)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                width: util.width,
                padding: EdgeInsets.symmetric(horizontal: util.width20),
                child: Column(
                  children: [
                    Container(
                      width: util.width,
                      padding: EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Color(0xfff3f3f3),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: !isAssetImage
                                  ? Image.network(
                                      profileImage,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      color: lightGrey,
                                      child: Center(
                                        child: Image.asset(
                                          profileImage,
                                          width: 32,
                                          height: 32,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          SizedBox(
                            width: 12,
                          ),
                          Text(
                              '${widget.astrologerFirstName} ${widget.astrologerLastName}',
                              style: TextStyle(
                                  color: blackColor,
                                  fontSize: util.fontSize16,
                                  fontFamily: 'FontSemiBold',
                                  height: 1.0)),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    Container(
                      width: util.width,
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Color(0xfff3f3f3),
                      ),
                      child: Column(
                        children: [
                          Padding(
                            padding: EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: util.width / 2.5,
                                  child: Text(
                                    'Date'.tr,
                                    style: TextStyle(
                                        fontFamily:
                                            AppFont.get(FontType.medium),
                                        fontSize: util.fontSize14,
                                        height: 1.0,
                                        color:
                                            blackColor.withValues(alpha: 0.5)),
                                  ),
                                ),
                                Text(':  '),
                                Expanded(
                                    child: Text(
                                  widget.bookingDate,
                                  style: TextStyle(
                                      fontFamily: AppFont.get(FontType.medium),
                                      fontSize: util.fontSize14,
                                      height: 1.0,
                                      color: blackColor),
                                ))
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: util.width / 2.5,
                                  child: Text(
                                    'Time'.tr,
                                    style: TextStyle(
                                        fontFamily:
                                            AppFont.get(FontType.medium),
                                        fontSize: util.fontSize14,
                                        height: 1.0,
                                        color:
                                            blackColor.withValues(alpha: 0.5)),
                                  ),
                                ),
                                Text(':  '),
                                Expanded(
                                    child: Text(
                                  widget.bookingTime,
                                  style: TextStyle(
                                      fontFamily: AppFont.get(FontType.medium),
                                      fontSize: util.fontSize14,
                                      height: 1.0,
                                      color: blackColor),
                                ))
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: util.width / 2.5,
                                  child: Text(
                                    'Consulting On'.tr,
                                    style: TextStyle(
                                        fontFamily:
                                            AppFont.get(FontType.medium),
                                        fontSize: util.fontSize14,
                                        height: 1.0,
                                        color:
                                            blackColor.withValues(alpha: 0.5)),
                                  ),
                                ),
                                Text(':  '),
                                Expanded(
                                    child: Text(
                                  widget.selectedCategories.map(
                                    (e) {
                                      final translated = e;
                                      return translated.isNotEmpty
                                          ? (translated[0].toUpperCase() +
                                                  translated.substring(1))
                                              .tr
                                          : translated.tr;
                                    },
                                  ).join(', '),
                                  style: TextStyle(
                                      fontFamily: AppFont.get(FontType.medium),
                                      fontSize: util.fontSize14,
                                      height: 1.0,
                                      color: blackColor),
                                )),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: util.width / 2.5,
                                  child: Text(
                                    'Language'.tr,
                                    style: TextStyle(
                                        fontFamily:
                                            AppFont.get(FontType.medium),
                                        fontSize: util.fontSize14,
                                        height: 1.0,
                                        color:
                                            blackColor.withValues(alpha: 0.5)),
                                  ),
                                ),
                                Text(':  '),
                                Expanded(
                                  child: Text(
                                    widget.selectedLanguages.map(
                                      (e) {
                                        final translated = e;
                                        return translated.isNotEmpty
                                            ? (translated[0].toUpperCase() +
                                                    translated.substring(1))
                                                .tr
                                            : translated.tr;
                                      },
                                    ).join(', '),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DashedLine(
                            color: blackColor.withValues(alpha: 0.2),
                            dashWidth: 3,
                          ),
                          if (bookingForName.isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(top: 12),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: util.width / 2.5,
                                    child: Text(
                                      'Booking for'.tr,
                                      style: TextStyle(
                                          fontFamily:
                                              AppFont.get(FontType.medium),
                                          fontSize: util.fontSize14,
                                          height: 1.0,
                                          color: blackColor.withValues(
                                              alpha: 0.5)),
                                    ),
                                  ),
                                  Text(':  '),
                                  Expanded(
                                    child: Text(
                                      bookingForRelation.isEmpty
                                          ? bookingForName
                                          : '$bookingForName ($bookingForRelation)',
                                      style: TextStyle(
                                          fontFamily:
                                              AppFont.get(FontType.semiBold),
                                          fontSize: util.fontSize14,
                                          height: 1.2,
                                          color: blackColor),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          Padding(
                            padding: EdgeInsets.only(bottom: 6, top: 12),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: util.width / 2.5,
                                  child: Text(
                                    'Date of Birth'.tr,
                                    style: TextStyle(
                                        fontFamily:
                                            AppFont.get(FontType.medium),
                                        fontSize: util.fontSize14,
                                        height: 1.0,
                                        color:
                                            blackColor.withValues(alpha: 0.5)),
                                  ),
                                ),
                                Text(':  '),
                                Expanded(
                                    child: Text(
                                  dob,
                                  style: TextStyle(
                                      fontFamily: AppFont.get(FontType.medium),
                                      fontSize: util.fontSize14,
                                      height: 1.0,
                                      color: blackColor),
                                ))
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: util.width / 2.5,
                                  child: Text(
                                    'Time of Birth'.tr,
                                    style: TextStyle(
                                        fontFamily:
                                            AppFont.get(FontType.medium),
                                        fontSize: util.fontSize14,
                                        height: 1.0,
                                        color:
                                            blackColor.withValues(alpha: 0.5)),
                                  ),
                                ),
                                Text(':  '),
                                Expanded(
                                    child: Text(
                                  tob,
                                  style: TextStyle(
                                      fontFamily: AppFont.get(FontType.medium),
                                      fontSize: util.fontSize14,
                                      height: 1.0,
                                      color: blackColor),
                                ))
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: util.width / 2.5,
                                  child: Text(
                                    'Place of Birth'.tr,
                                    style: TextStyle(
                                        fontFamily:
                                            AppFont.get(FontType.medium),
                                        fontSize: util.fontSize14,
                                        height: 1.0,
                                        color:
                                            blackColor.withValues(alpha: 0.5)),
                                  ),
                                ),
                                Text(':  '),
                                Expanded(
                                    child: Text(
                                  pob,
                                  style: TextStyle(
                                      fontFamily: AppFont.get(FontType.medium),
                                      fontSize: util.fontSize14,
                                      height: 1.0,
                                      color: blackColor),
                                )),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: util.width / 2.5,
                                  child: Text(
                                    'Rasi'.tr,
                                    style: TextStyle(
                                        fontFamily:
                                            AppFont.get(FontType.medium),
                                        fontSize: util.fontSize14,
                                        height: 1.0,
                                        color:
                                            blackColor.withValues(alpha: 0.5)),
                                  ),
                                ),
                                Text(':  '),
                                Expanded(
                                    child: Text(
                                  rasi,
                                  style: TextStyle(
                                      fontFamily: AppFont.get(FontType.medium),
                                      fontSize: util.fontSize14,
                                      height: 1.0,
                                      color: blackColor),
                                )),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: util.width / 2.5,
                                  child: Text(
                                    'Nakshatram'.tr,
                                    style: TextStyle(
                                        fontFamily:
                                            AppFont.get(FontType.medium),
                                        fontSize: util.fontSize14,
                                        height: 1.0,
                                        color:
                                            blackColor.withValues(alpha: 0.5)),
                                  ),
                                ),
                                Text(':  '),
                                Expanded(
                                  child: Text(
                                    nakshatram,
                                    style: TextStyle(
                                      fontFamily: AppFont.get(FontType.medium),
                                      fontSize: util.fontSize14,
                                      height: 1.0,
                                      color: blackColor,
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    ///Promo code Section
                    SizedBox(
                      height: 12,
                    ),
                    PromoCodeContainer(
                      // planId: null,
                      currency: widget.currency,
                      applyBorderColor: astroUserConsultBG,
                      applyFontColor: astroUserConsultBG,
                      backgroundColor: Color(0xfff3f3f3),
                      fontColor: blackColor.withValues(alpha: 0.5),
                      containerBorderColor: blackColor,
                      couponType: 'consultation',
                      amount: widget.consultingFee,
                      lockedCode:
                          referralLocked ? kPartnerCheckoutCode : null,
                      lockedPricing: referralPricing,
                      isReferralLock: referralLocked,
                      onCouponApplied: (amount) {
                        setState(() {
                          if (amount == null) {
                            if (referralLocked) return;
                            fee = originalConsultingFee;
                            cgst = originalCgst;
                            sgst = originalSgst;
                            totalAmount = originalTotalAmount;
                            discountAmount = 0;
                            displayPlanFee = originalConsultingFee;
                            couponId = '';
                          } else {
                            couponId = amount.couponId > 0
                                ? amount.couponId.toString()
                                : '';
                            discountAmount = amount.discount;
                            displayPlanFee = amount.planPrice > 0
                                ? amount.planPrice
                                : originalConsultingFee;
                            fee = amount.discountedPrice;
                            cgst = amount.cgstAmount;
                            sgst = amount.sgstAmount;
                            totalAmount = amount.finalPrice;
                          }
                        });
                      },
                    ),
                    SizedBox(
                      height: 12,
                    ),
                    DashedLine(
                      color: blackColor.withValues(alpha: 0.2),
                      dashWidth: 3,
                    ),
                    SizedBox(
                      height: 12,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Consultation Fee'.tr,
                          style: TextStyle(
                              fontFamily: AppFont.get(FontType.medium),
                              fontSize: MyUtility(context).fontSize14,
                              color: blackColor.withValues(alpha: 0.8),
                              height: 1.0),
                        ),
                        Text(
                          '${widget.currency == 'INR' ? '₹' : '\$'} ${displayPlanFee.toStringAsFixed(2)}/-',
                          style: TextStyle(
                              fontFamily: AppFont.get(FontType.medium),
                              fontSize: MyUtility(context).fontSize14,
                              color: blackColor.withValues(alpha: 0.8),
                              height: 1.0),
                        )
                      ],
                    ),
                    if (discountAmount > 0) ...[
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            (referralLocked ? 'Referral discount' : 'Discount')
                                .tr,
                            style: TextStyle(
                                fontFamily: AppFont.get(FontType.medium),
                                fontSize: MyUtility(context).fontSize14,
                                color: blackColor.withValues(alpha: 0.8),
                                height: 1.0),
                          ),
                          Text(
                            '${widget.currency == 'INR' ? '₹' : '\$'} ${discountAmount.toStringAsFixed(2)}/-',
                            style: TextStyle(
                                fontFamily: AppFont.get(FontType.medium),
                                fontSize: MyUtility(context).fontSize14,
                                color: blackColor.withValues(alpha: 0.8),
                                height: 1.0),
                          )
                        ],
                      ),
                    ],
                    SizedBox(
                      height: 8,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'CGST',
                          style: TextStyle(
                              fontFamily: AppFont.get(FontType.medium),
                              fontSize: MyUtility(context).fontSize14,
                              color: blackColor.withValues(alpha: 0.8),
                              height: 1.0),
                        ),
                        Text(
                          '${widget.currency == 'INR' ? '₹' : '\$'} ${cgst.toStringAsFixed(2)}/-',
                          style: TextStyle(
                              fontFamily: AppFont.get(FontType.medium),
                              fontSize: MyUtility(context).fontSize14,
                              color: blackColor.withValues(alpha: 0.8),
                              height: 1.0),
                        )
                      ],
                    ),
                    SizedBox(
                      height: 8,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'SGST',
                          style: TextStyle(
                              fontFamily: AppFont.get(FontType.medium),
                              fontSize: MyUtility(context).fontSize14,
                              color: blackColor.withValues(alpha: 0.8),
                              height: 1.0),
                        ),
                        Text(
                          '${widget.currency == 'INR' ? '₹' : '\$'} ${sgst.toStringAsFixed(2)}/-',
                          style: TextStyle(
                              fontFamily: AppFont.get(FontType.medium),
                              fontSize: MyUtility(context).fontSize14,
                              color: blackColor.withValues(alpha: 0.8),
                              height: 1.0),
                        )
                      ],
                    ),
                    SizedBox(
                      height: 12,
                    ),
                    DashedLine(
                      color: blackColor.withValues(alpha: 0.2),
                      dashWidth: 3,
                    ),
                    SizedBox(
                      height: 12,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Fee'.tr,
                          style: TextStyle(
                              fontFamily: 'FontSemiBold',
                              fontSize: MyUtility(context).fontSize16,
                              color: blackColor,
                              height: 1.0),
                        ),
                        Text(
                          '${widget.currency == 'INR' ? '₹' : '\$'} ${totalAmount.toStringAsFixed(2)}/-',
                          style: TextStyle(
                              fontFamily: 'FontSemiBold',
                              fontSize: MyUtility(context).fontSize20,
                              color: blackColor,
                              height: 1.0),
                        )
                      ],
                    ),
                    SizedBox(
                      height: 12,
                    ),
                    DashedLine(
                      color: blackColor.withValues(alpha: 0.2),
                      dashWidth: 3,
                    ),
                    SizedBox(
                      height: 12,
                    ),
                    Text(
                      'Send calendar invite to'.tr,
                      style: TextStyle(
                        fontFamily: AppFont.get(FontType.semiBold),
                        fontSize: util.fontSize14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Used only for this booking. Not saved on the family member profile.'.tr,
                      style: TextStyle(
                        fontFamily: AppFont.get(FontType.medium),
                        fontSize: util.fontSize12,
                        color: blackColor.withValues(alpha: 0.55),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text(
                            email.isEmpty
                                ? 'Use my email'.tr
                                : '${'Use my email'.tr} ($email)',
                          ),
                          selected: useAccountInviteEmail,
                          onSelected: (_) =>
                              setState(() => useAccountInviteEmail = true),
                        ),
                        ChoiceChip(
                          label: Text('Enter another email'.tr),
                          selected: !useAccountInviteEmail,
                          onSelected: (_) =>
                              setState(() => useAccountInviteEmail = false),
                        ),
                      ],
                    ),
                    if (!useAccountInviteEmail) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: inviteEmailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Invite email'.tr,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: canShareHoroscope,
                          onChanged: (value) {
                            setState(() {
                              canShareHoroscope = value!;
                              showShareError = false;
                            });
                          },
                          activeColor: Color(0xFFA2C14D),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(2),
                          ),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            PlatformTextConfig.astrologerUserShareHoroscope.tr,
                            style: TextStyle(
                                fontFamily: AppFont.get(FontType.medium),
                                fontSize: util.fontSize14,
                                height: 1.3,
                                color: blackColor.withValues(alpha: 0.7)),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: showShareError ? 20 : 5),
                    showShareError
                        ? Text(
                            PlatformTextConfig
                                .astrologerUserShareHoroscopeError.tr,
                            style: TextStyle(
                                fontSize: util.fontSize12,
                                fontFamily: AppFont.get(FontType.medium),
                                color: errorColor,
                                height: 1.0),
                          )
                        : SizedBox.shrink(),
                    SizedBox(
                      height: util.height20,
                    ),
                  ],
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () async {
              if (canShareHoroscope) {
                final invite = useAccountInviteEmail
                    ? email
                    : inviteEmailController.text.trim();
                if (!useAccountInviteEmail &&
                    !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(invite)) {
                  showErrorSnackBar(context, 'Enter a valid invite email.'.tr);
                  return;
                }
                TimeRange result = convertDateAndTimeRangeToISO(
                    widget.bookingDate, widget.bookingTime);
                CustomLoader.show(context, loaderColor: astroUserConsultBG);
                final relatedProfileId = await getActiveRelatedProfileId();
                var response = await consultationService.astroConsultBooking(
                  startTime: result.startTime,
                  endTime: result.endTime,
                  shareHoroscope: canShareHoroscope,
                  languages: widget.selectedLanguages,
                  category: widget.selectedCategories,
                  astrologerId: widget.astrologerId,
                  amount: fee.toInt(),
                  currency: widget.currency == 'INR' ? 'INR' : 'USD',
                  couponId: couponId,
                  inviteEmail: invite,
                  relatedProfileId: relatedProfileId,
                );
                CustomLoader.hide();
                print(
                    'Response: ${response?.key}, ${response?.amount}, ${response?.id}');

                ///Payment Process
                if (response != null) {
                  try {
                    await FacebookAppEventsService.instance.logInitiatedCheckout(
                      contentId: widget.astrologerId.toString(),
                      contentType: 'consultation',
                      totalPrice: fee,
                      currency: widget.currency == 'INR' ? 'INR' : 'USD',
                    );
                    var options = {
                      'key': response.key,
                      'amount': response.amount,
                      'currency': response.currency,
                      'name': 'Teksage',
                      'description': 'Consultation Payment',
                      'order_id': response.id,
                      'prefill': {'contact': mobileNumber, 'email': email},
                    };
                    _razorpay.open(options);
                  } catch (e) {
                    showErrorSnackBar(context, 'Please Contact Support team!');
                    setState(() => isLoading = false);
                  }
                } else {
                  print('Booking failed, response is null');
                  if (!context.mounted) return;
                  showErrorSnackBar(
                    context,
                    consultationService.lastBookingError ??
                        'Unable to book this slot. Please try again.'.tr,
                  );
                }
              } else {
                setState(() {
                  showShareError = true;
                });
              }
            },
            child: Container(
              width: util.width,
              margin: EdgeInsets.symmetric(horizontal: util.width20),
              padding: EdgeInsets.symmetric(vertical: 16, horizontal: 5),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: astroUserConsultBG),
              child: Text(
                'Confirm & Proceed to Pay'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontFamily: 'FontSemiBold',
                    fontSize: util.fontSize18,
                    height: 1.0,
                    color: whiteColor),
              ),
            ),
          ),
          SizedBox(
            height: util.height30,
          )
        ],
      ),
    );
  }
}
