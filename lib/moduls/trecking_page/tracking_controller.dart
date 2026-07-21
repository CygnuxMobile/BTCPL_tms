import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app_routes.dart';
import '../../model/trecking_model/tracking_request.dart';
import '../../model/trecking_model/tracking_response.dart';
import '../../utils/pref.dart';
import '../../utils/tmsapi_method.dart';
import '../../utils/tmsapp_api.dart';
import '../../widgets/tost.dart';
import '../home_page/dash_board_controller.dart';

class TrackingController extends GetxController {
  DashBoardController dashBoardController = Get.put(DashBoardController());
  List<GetTrackingDatum> getTrackingData = <GetTrackingDatum>[];

  late TreckingResponse treckingResponse;

  String docketNumber = "";
  String docketDate = "";
  String location = "";
  String billingParty = "";
  String consignee = "";
  String orgncd = "";
  String destcd = "";
  String podPath = "";
  String consignor = "";
  String noOfPkgs = "";
  String status = "";
  String Image = "";

  ///Tracking Api
  trackingApi(BuildContext context) async {
    context.loaderOverlay.show();
    final dio.Response response = await WebService.tmsPostRequest(
      url: ApiService.trackingDetails,
      body: treckingRequestToJson(
        TreckingRequest(docketNo: dashBoardController.trackingNumber.text),
      ),
    );
    try {
      context.loaderOverlay.hide();
      if (response.statusCode == 200) {
        treckingResponse = treckingResponseFromJson(response.data);
        if (treckingResponse.status == 200) {
          getTrackingData = treckingResponse.trackingData.getTrackingData;
          addValue();
          Get.toNamed(AppRoutes.treckingScreen);
          TmsToast.msg('Success');
        } else {
          TmsToast.msg(treckingResponse.message);
        }
      } else {
        TmsToast.msg("Tracking - ${response.statusMessage!}");
      }
    } catch (error) {
      TmsToast.msg("Tracking error - ${error.toString()}");
      // Tost.msg(error.toString());
    }
  }

  addValue() {
    docketNumber = treckingResponse.trackingData.docketno;
    docketDate = treckingResponse.trackingData.dockdt;
    location = treckingResponse.trackingData.originDest;
    billingParty = treckingResponse.trackingData.billingParty;
    consignee = treckingResponse.trackingData.cnee;
    consignor = treckingResponse.trackingData.cnor;
    noOfPkgs = treckingResponse.trackingData.pkgsno;
    orgncd = treckingResponse.trackingData.orgncd;
    destcd = treckingResponse.trackingData.destcd;
    Image =
        "https://bhorgroup.cygnux.in/Images/FMScanDocument/${treckingResponse.trackingData.podName}";
  }

  Future<void> downloadPdf(BuildContext context) async {
    final String docNo = docketNumber;
    final String companyCode = Pref().getCompanyCode();
    final String url = "${ApiService.downloadDocketPdf}?docketNo=$docNo&companyCode=$companyCode";

    WebService.logger.i("Download PDF Started: $url");

    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      WebService.logger.i("Download PDF URL Launched Successfully");

      Get.defaultDialog(
        title: "Download Link",
        middleText: "PDF is opening in your browser.\n\nPath: $url",
        backgroundColor: const Color(0xff232F34),
        titleStyle: TextStyle(color: Colors.white),
        middleTextStyle: TextStyle(color: Colors.white, fontSize: 12),
        textConfirm: "OK",
        confirmTextColor: Colors.white,
        onConfirm: () => Get.back(),
      );
    } catch (e) {
      WebService.logger.e("Could not launch PDF URL: $url", error: e);
      TmsToast.msg("Could not launch PDF URL");
    }
  }
}
