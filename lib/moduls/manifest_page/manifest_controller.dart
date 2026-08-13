import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../app_routes.dart';
import '../../model/manifest_model/manifest_credential.dart';
import '../../model/manifest_model/manifest_details.dart';
import '../../model/manifest_model/manifest_submit.dart';
import '../../model/manifest_model/prepare_manifest_success.dart';
import '../../utils/pref.dart';
import '../../utils/tmsapi_method.dart';
import '../../utils/tmsapp_api.dart';
import '../../widgets/custom_loader.dart';
import '../../widgets/manifest_widgets/custom_alertdialog.dart';
import '../../widgets/submit_alert_dialog.dart';
import '../../widgets/tost.dart';
import '../docket_page/docket_controller.dart';
import '../qr_page/qr_scan_ontroller.dart';

class ManifestController extends GetxController {
  RxList<Data> checkValidSerialNoDataList = <Data>[].obs;
  List<Bcserial> scanList = <Bcserial>[].obs;
  Rx<DataStatus> dataStatus = DataStatus.loading.obs;
  RxList<DocketManifest> docketManifest = <DocketManifest>[].obs;
  RxList<Serial> serial = <Serial>[].obs;
  FocusNode hideTextFocus = FocusNode();
  FocusNode scanFocusNode = FocusNode();

  // String datetime = ();

  TextEditingController manifestScanController = TextEditingController();

  // Observable for search/entry text
  var searchText = "".obs;

  // Getter for filtered list
  List<Data> get filteredList {
    if (searchText.value.isEmpty) {
      return checkValidSerialNoDataList;
    }
    return checkValidSerialNoDataList
        .where((item) =>
            item.dockno!.toLowerCase().contains(searchText.value.toLowerCase()))
        .toList();
  }

  // final player = AudioPlayer();

  RxString toLocation = '${Pref().getNextLocation()}'.obs;

  String tampScan = '';
  
  final Dio _dio = Dio();
  
  Timer? _scanTimer;

  void onScanChanged(BuildContext context, String value) {
    searchText.value = value.trim(); // Update search text for filtering
    
    // Automatic timer removed per request. 
    // API calls now only happen on Search button tap or Enter key.
    if (value.trim() != tampScan) {
      tampScan = '';
    }
  }

  @override
  void onClose() {
    _scanTimer?.cancel();
    super.onClose();
  }

  checkValidSerialNoPost(String code) async {
    try {
      AppLoader().show();
      String baseLoc = Pref().getBaseLocation();
      String nextLoc = Pref().getNextLocation();
      print("Base Location from Pref: $baseLoc");
      print("Next Location from Pref: $nextLoc");
      
      var requestBody = checkValidSerialNoSendToJson(
        CheckValidSerialNoSend(
          brcd: baseLoc,
          nextLocation: nextLoc,
          bcserialNo: code.trim(),
        ),
      );
      
      print("CheckValidSerialNoForMF Request: $requestBody");
      var response = await WebService.tmsPostRequest(
        url: ApiService.checkValidSerialNoForMF,
        body: requestBody,
      );
      print("CheckValidSerialNoForMF Response Status: ${response.statusCode}");
      print("CheckValidSerialNoForMF Response Data: ${response.data}");
      tampScan = '';
      return checkValidSerialNoresponseFromJson(response.data);
    } catch (err) {
      manifestScanController.clear();
      print("CheckValidSerialNoForMF Error: $err");
      return null;
    } finally {
      AppLoader().hide();
    }
  }

  Future<void> checkValidSerialData(context, String code) async {
    print("checkValidSerialData called with code: $code");
    try {
      CheckValidSerialNoresponse? response;
      if (tampScan.isEmpty) {
        tampScan = code.trim();
        response = await checkValidSerialNoPost(code);
        if (response == null) {
          tampScan = '';
          manifestScanController.clear();
          TmsToast.msg("Network Error or Invalid Response");
          return;
        }
      } else {
        // If already scanning this code, just return
        if (tampScan == code.trim()) return;
        
        // If scanning a different code, we should wait or handle it. 
        // For simplicity, we'll allow the new one if tampScan is empty.
        // But here it's NOT empty.
        return; 
      }

      if (response.data.dockno != null &&
          response.data.dockno!.isNotEmpty) {
        checkValidSerialNoDataList.add(response.data);
        dataStatus(DataStatus.completed);
        manifestScanController.clear();
        ScanMode(context, code, response.data);
      } else {
        tampScan = '';
        manifestScanController.clear();
        await mfAlertDialog(
            context: context,
            title: 'Invalid',
            description: 'Wrong Scan Code.',
            cancelOnTap: () {
              Get.back();
            },
            onTap: () {
              Get.back();
            },
            onTapText: 'Ok');
      }
    } catch (err) {
      tampScan = '';
      manifestScanController.clear();
      dataStatus(DataStatus.error);
      TmsToast.msg("Something went wrong: $err");
    }
  }

  bool isScan = false;

  ScanMode(BuildContext context, String code, Data data) {
    print("ScanMode called for code: $code");
    Get.snackbar(
      "Scanned",
      "${code} no. scan successfully",
      snackPosition: SnackPosition.TOP,
      duration: Duration(seconds: 1),
      backgroundColor: Colors.green[300],
      colorText: Colors.white,
      borderRadius: 10.0,
      margin: EdgeInsets.all(10.0),
    );
    if (data.bcserials != null && data.bcserials!.isNotEmpty) {
      for (var bcSerialsList in data.bcserials!) {
        bcSerialsList.isScanPkg = true;
      }
      checkValidSerialNoDataList.refresh();
    }
  }

  docketManifestAdd() {
    docketManifest.clear();
    serial.clear();
    for (int i = 0; i < checkValidSerialNoDataList.length; i++) {
      var item = checkValidSerialNoDataList[i];
      int docketScannedPkgs = 0;
      
      if (item.bcserials != null && item.bcserials!.isNotEmpty) {
        // Handle dockets WITH box scanning
        for (int k = 0; k < item.bcserials!.length; k++) {
          if (item.bcserials![k].isScanPkg == true) {
            docketScannedPkgs++;
            serial.add(Serial(
                bcserialNo: item.bcserials![k].bcSerialNo,
                docksf: item.docksf!));
          }
        }
      } else {
        // Handle direct dockets (NO box scanning)
        docketScannedPkgs = item.totalPkg ?? 0;
      }

      double weightLb = 0;
      if (item.totalPkg != null && item.totalPkg! > 0) {
        double avgWeight = (item.actuwt ?? 0) / item.totalPkg!;
        weightLb = avgWeight * docketScannedPkgs;
      }

      docketManifest.add(
        DocketManifest(
          dockno: item.dockno!,
          docksf: item.docksf!,
          packagesLb: docketScannedPkgs,
          weightLb: weightLb.toInt(),
          orgCode: item.orgCode!,
          reDestCode: item.reDestCode!,
          docketDate: item.docketDate!,
          pkgsno: item.totalPkg!,
          actuwt: item.actuwt!,
          newRate: 0,
          ratetype: '1',
        ),
      );
    }
    print('-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=');
    print('=====${docketManifest[0].dockno}');
    print('=====${docketManifest[0].docksf}');
    print('=====${docketManifest[0].packagesLb}');
    print('=====${docketManifest[0].weightLb}');
  }

  RxInt countScan(i) {
    var item = checkValidSerialNoDataList[i];
    if (item.bcserials == null || item.bcserials!.isEmpty) {
      return (item.totalPkg ?? 0).obs;
    }
    
    int scanCount = 0;
    for (int j = 0; j < item.bcserials!.length; j++) {
      if (item.bcserials![j].isScanPkg == true) {
        scanCount++;
      }
    }
    return scanCount.obs;
  }

  String lastScanNo(i) {
    var item = checkValidSerialNoDataList[i];
    if (item.bcserials == null || item.bcserials!.isEmpty) {
      return item.dockno ?? "";
    }

    String lastScan = "";
    for (int j = 0; j < item.bcserials!.length; j++) {
      if (item.bcserials![j].isScanPkg == true) {
        lastScan = item.bcserials![j].bcSerialNo;
      }
    }
    return lastScan;
  }

  String LocationName(value) {
    String locationName = value;
    String locationCode = locationName.split("-")[0].replaceAll(" ", "");

    return locationCode;
  }

  Future<PrepareManifest?> prepareManifestSubmit() async {
      Get.back();
      AppLoader().show();
      final response = await _dio.post(
        ApiService.prepareManifest,
        data: prepareManifestToJson(
          PrepareManifest(
              baseLocationCode: Pref().getBaseLocation(),
              baseCompanyCode: Pref().getCompanyCode(),
              vehno: '',
              baseUserName: Pref().getUserName(),
              lsDate:
                  '${DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()).toString().replaceFirst(' ', 'T')}Z',
              baseFinYear: Pref().getFinYear().substring(0, 4),
              vehicleType: 'O',
              mFTransportMode: 'S',
              nextloc: Pref().getNextLocation(),
              docketManifests: docketManifest,
              serials: serial),
        ),
        options: Options(
            method: 'POST',
            headers: {"Content-Type": "application/json"},
            responseType: ResponseType.plain),
      );
      print("-------${response.data}");
 // Hide loader after API response
      AppLoader().hide();
      try {
      if (response.statusCode == 200) {
        PrepareManifestResponse prepareManifestSubmit =
            prepareManifestResponseFromJson(response.data);

        checkValidSerialNoDataList.clear();
        
        TmsAlertDialog(
          context: Get.context!,
          title: "Manifest Prepared Successfully",
          description: "Manifest No: ${prepareManifestSubmit.data}",
          onTapText: "OK",
          buttonSize: const Size(100, 40),
          isShowImage: true,
          onPressed: () {
            Get.back(); // close dialog
            Get.offAllNamed(AppRoutes.dashboardScreen);
          },
        );
      } else {
        TmsToast.msg('Something is wrong: ${response.statusCode}');
      }
    } catch (err) {
      print(err);
      TmsToast.msg('Submission failed: $err');
      return null;
    }
    return null;
  }

  Future<void> checkScanResult(BuildContext context, String input) async {
    print("checkScanResult called with input: $input");
    if (Pref().getBaseLocation().isEmpty) {
      TmsToast.msg("Please select Base Location first");
      return;
    }
    if (Pref().getNextLocation().isEmpty) {
      TmsToast.msg("Please select Next Location first");
      return;
    }

    if (input.trim().isEmpty) return;

    await _processSingleCode(context, input.trim());

    manifestScanController.clear();
    searchText.value = "";
  }

  Future<void> _processSingleCode(BuildContext context, String code) async {
    print("_processSingleCode called with code: $code");

    int showOne = 0;
    int one = 0;
    bool isSerial = false, isScanPkg = false;

    // First, check if the code matches any docket number already in our list
    if (checkValidSerialNoDataList.any((item) => item.dockno == code)) {
      return;
    }

    if (checkValidSerialNoDataList.isNotEmpty) {
      for (var tapCheckValidSerialNoDataList in checkValidSerialNoDataList) {
        if (tapCheckValidSerialNoDataList.bcserials!.isNotEmpty) {
          for (var data in tapCheckValidSerialNoDataList.bcserials!) {
            if (code == data.bcSerialNo) {
              isSerial = true;
              bool allScan = tapCheckValidSerialNoDataList.bcserials!
                  .every((element) => element.isScanPkg == true);
              if (!allScan) {
                if (Pref().getMfScan() == true) {
                  tapCheckValidSerialNoDataList.bcserials!
                      .every((element) => element.isScanPkg = true);
                  isSerial = true;
                  showOne++;
                  checkValidSerialNoDataList.refresh();
                  if (showOne <= 1) {
                    manifestScanController.clear();
                    Get.snackbar(
                      "$code",
                      "Scan successfully",
                      snackPosition: SnackPosition.TOP,
                      duration: Duration(seconds: 1),
                      backgroundColor: Colors.green[300],
                      colorText: Colors.white,
                      borderRadius: 10.0,
                      margin: EdgeInsets.all(10.0),
                    );
                  }
                } else {
                  isSerial = true;
                  if (data.isScanPkg == false) {
                    data.isScanPkg = true;
                    manifestScanController.clear();
                    Get.snackbar(
                      "$code",
                      "Scan successfully",
                      snackPosition: SnackPosition.TOP,
                      duration: Duration(seconds: 1),
                      backgroundColor: Colors.green[300],
                      colorText: Colors.white,
                      borderRadius: 10.0,
                      margin: EdgeInsets.all(10.0),
                    );

                    checkValidSerialNoDataList.refresh();
                  } else {
                    isScanPkg = true;
                    manifestScanController.clear();
                  }
                }
              } else {
                isScanPkg = true;
                one++;
                if (one == 1) {
                  manifestScanController.clear();
                  Get.snackbar(
                    "Scanned",
                    "Already scan this number",
                    snackPosition: SnackPosition.TOP,
                    duration: Duration(seconds: 1),
                    backgroundColor: Colors.red[300],
                    colorText: Colors.white,
                    borderRadius: 10.0,
                    margin: EdgeInsets.all(10.0),
                  );
                }
              }
            }
          }
        }
      }
      if (!isSerial) {
        await checkValidSerialData(context, code);
      }

      if (isScanPkg) {
        manifestScanController.clear();
        Get.snackbar(
          "Scanned",
          "Already scan this number",
          snackPosition: SnackPosition.TOP,
          duration: Duration(seconds: 1),
          backgroundColor: Colors.red[300],
          colorText: Colors.white,
          borderRadius: 10.0,
          margin: EdgeInsets.all(10.0),
        );
      }
    } else {
      await checkValidSerialData(context, code);
    }
  }
}
