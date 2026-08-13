import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../model/drs_model/drs_generate/vendor_type_model.dart';
import '../../model/drs_model/drs_generate/vendor_list_model.dart';
import '../../model/drs_model/drs_generate/vehicle_list_model.dart';
import '../../model/drs_model/drs_generate/vehicle_details_model.dart';
import '../../model/drs_model/drs_generate/driver_list_model.dart';
import '../../model/drs_model/drs_generate/driver_details_model.dart';
import '../../model/drs_model/update_part_b_response.dart';
import '../../model/drs_model/generate_consolidated_response.dart';
import '../../model/thc_model/thc_generate/available_mf_model.dart';
import '../../model/thc_model/thc_generate/prepare_thc_full_model.dart';
import '../../model/thc_model/thc_generate/route_list_model.dart';
import '../../model/thc_model/thc_generate/tripsheet_details_model.dart';
import '../../utils/pref.dart';
import '../../utils/tmsapi_method.dart';
import '../../utils/tmsapp_api.dart';
import '../../widgets/custom_loader.dart';
import '../../widgets/submit_alert_dialog.dart';
import '../../widgets/tms_button.dart';
import '../../widgets/tms_richtext.dart';
import '../../widgets/tost.dart';
import '../home_page/dash_board_controller.dart';

class THCGenerateController extends GetxController {
  final formKey = GlobalKey<FormState>();
  AppLoader appLoader = AppLoader();
  DashBoardController dashBoardController = Get.find<DashBoardController>();

  // Text Controllers
  final thcDateController = TextEditingController(text: DateFormat('dd MMMM yyyy').format(DateTime.now()));
  final mobileNoController = TextEditingController();
  final driverNameController = TextEditingController();
  final loadingSupervisorController = TextEditingController();
  final manualVendorNameController = TextEditingController();
  final manualVehicleNoController = TextEditingController();

  // Observable Data Lists
  var routeList = <RouteItem>[].obs;
  var vendorTypeList = <VendorTypeItem>[].obs;
  var vendorList = <VendorItem>[].obs;
  var vehicleList = <VehicleItem>[].obs;
  var driverList = <DriverListItem>[].obs;
  var availableManifests = <AvailableMFItem>[].obs;
  var selectedManifests = <AvailableMFItem>[].obs;

  // Selected Values
  var selectedRoute = Rxn<RouteItem>();
  var selectedVendorType = Rxn<VendorTypeItem>();
  var selectedVendor = Rxn<VendorItem>();
  var selectedVehicle = Rxn<VehicleItem>();
  var selectedDriver = Rxn<DriverListItem>();

  var selectedRouteName = "".obs;
  var selectedVendorName = "".obs;
  var selectedVehicleNo = "".obs;

  // Vehicle & Driver Details
  var vehicleDetails = Rxn<VehicleDetailItem>();
  var driverDetails = Rxn<DriverDetailsData>();
  var tripsheetNo = "".obs;

  @override
  void onInit() {
    super.onInit();
    fetchRoutes();
    fetchVendorTypes();
  }

  Future<void> fetchRoutes() async {
    try {
      var body = jsonEncode({
        "location": Pref().getBaseLocation(),
        "routeType": "S"
      });
      var response = await WebService.tmsPostRequest(
        url: ApiService.getRoutesFromRouteType,
        body: body,
      );
      if (response.statusCode == 200) {
        var res = routeListResponseFromJson(response.data);
        routeList.assignAll(res.data.myRouteCodes);
      }
    } catch (e) {
      TmsToast.msg("Error fetching routes: $e");
    }
  }

  Future<void> fetchVendorTypes() async {
    try {
      var response = await WebService.tmsPostRequest(
        url: ApiService.getVendorType,
        body: jsonEncode({"routeMode": "M", "moduleID": "4"}),
      );
      if (response.statusCode == 200) {
        var res = vendorTypeResponseFromJson(response.data);
        vendorTypeList.assignAll(res.data.venders);
      }
    } catch (e) {
      TmsToast.msg("Error fetching vendor types: $e");
    }
  }

  Future<void> fetchVendors(String vendorTypeCode) async {
    try {
      var response = await WebService.tmsPostRequest(
        url: ApiService.getVendorsFromVendorType,
        body: jsonEncode({
          "vendor_Type": vendorTypeCode,
          "location": Pref().getBaseLocation(),
          "username": Pref().getUserId(),
          "documentType": "1" // THC is 1
        }),
      );
      if (response.statusCode == 200) {
        var res = vendorListResponseFromJson(response.data);
        vendorList.assignAll(res.data.venderscodes);
      }
    } catch (e) {
      TmsToast.msg("Error fetching vendors: $e");
    }
  }

  void resetVendorAndVehicle() {
    vendorList.clear();
    vehicleList.clear();
    selectedVendor.value = null;
    selectedVehicle.value = null;
    selectedVendorName.value = "";
    selectedVehicleNo.value = "";
    tripsheetNo.value = "";
    driverNameController.clear();
    mobileNoController.clear();
    vehicleDetails.value = null;
    driverDetails.value = null;
  }

  Future<void> fetchVehicles(String vendorCode, String vendorTypeCode) async {
    try {
      var response = await WebService.tmsPostRequest(
        url: ApiService.getVehicleFromVendor,
        body: jsonEncode({
          "vendor_Type": vendorCode,
          "vendor_Type_Code": vendorTypeCode
        }),
      );
      if (response.statusCode == 200) {
        var res = vehicleListResponseFromJson(response.data);
        vehicleList.assignAll(res.data.mvLists);
      }
    } catch (e) {
      TmsToast.msg("Error fetching vehicles: $e");
    }
  }

  Future<void> fetchVehicleDetails(String vehicleNo) async {
    try {
      var response = await WebService.tmsPostRequest(
        url: ApiService.getVehicleDetails,
        body: jsonEncode({"vehicleNo": vehicleNo}),
      );
      if (response.statusCode == 200) {
        var res = vehicleDetailsResponseFromJson(response.data);
        if (res.data.getVehicle.isNotEmpty) {
          vehicleDetails.value = res.data.getVehicle.first;
          fetchTripsheetNo(vehicleNo);
        }
      }
    } catch (e) {
      TmsToast.msg("Error fetching vehicle details: $e");
    }
  }

  Future<void> fetchTripsheetNo(String vehicleNo) async {
    try {
      var response = await WebService.tmsGetRequest(
        "${ApiService.getTripsheetNo}?vehno=$vehicleNo",
      );
      if (response.statusCode == 200) {
        var res = tripsheetNoResponseFromJson(response.data);
        if (res.status == 200 && res.data.isNotEmpty) {
          // Find first valid vSlipNo that isn't "--Select--"
          String validVSlip = "";
          for (var item in res.data) {
            if (item.vSlipNo.isNotEmpty && item.vSlipNo != "--Select--") {
              validVSlip = item.vSlipNo;
              break;
            }
          }

          if (validVSlip.isNotEmpty) {
            tripsheetNo.value = validVSlip;
            fetchTripSheetDriverDetails(validVSlip);
          } else {
            tripsheetNo.value = "";
          }
        } else {
          tripsheetNo.value = "";
        }
      }
    } catch (e) {
      TmsToast.msg("Error fetching tripsheet number: $e");
    }
  }

  Future<void> fetchTripSheetDriverDetails(String vSlipNo) async {
    try {
      var response = await WebService.tmsGetRequest(
        "${ApiService.getTripSheetDriverDetails}?VslipNo=$vSlipNo",
      );
      if (response.statusCode == 200) {
        var res = driverDetailsResponseFromJson(response.data);
        if (res.status == 200) {
          driverDetails.value = res.data;
          driverNameController.text = res.data.driver_Name;
          mobileNoController.text = res.data.mobileno;
        }
      }
    } catch (e) {
      TmsToast.msg("Error fetching tripsheet driver details: $e");
    }
  }

  Future<void> fetchDrivers(String prefix) async {
    try {
      var response = await WebService.tmsPostRequest(
        url: "${ApiService.getDriverList}?Prefix=$prefix",
        body: "",
      );
      if (response.statusCode == 200) {
        var res = driverListResponseFromJson(response.data);
        driverList.assignAll(res.data);
      }
    } catch (e) {
      TmsToast.msg("Error fetching drivers: $e");
    }
  }

  Future<void> fetchDriverDetails(String driverName) async {
    try {
      var response = await WebService.tmsPostRequest(
        url: "${ApiService.getDriverDetails}?DriverName=$driverName",
        body: "",
      );
      if (response.statusCode == 200) {
        var res = driverDetailsResponseFromJson(response.data);
        driverDetails.value = res.data;
        mobileNoController.text = res.data.mobileno;
        driverNameController.text = res.data.driver_Name;
      }
    } catch (e) {
      TmsToast.msg("Error fetching driver details: $e");
    }
  }

  Future<void> fetchAvailableManifests(String routeLocation) async {
    try {
      var body = jsonEncode({
        "location": routeLocation,
        "isBCProcess": "N",
        "thcDate": thcDateController.text,
        "baseCompanyCode": Pref().getCompanyCode(),
      });
      var response = await WebService.tmsPostRequest(
        url: ApiService.getMFListFromRouteInTHC,
        body: body,
      );
      if (response.statusCode == 200) {
        var res = availableMFResponseFromJson(response.data);
        availableManifests.assignAll(res.data.mfLists);
      }
    } catch (e) {
      TmsToast.msg("Error fetching available manifests: $e");
    }
  }

  var isLoadingSubmit = false.obs;

  Future<void> submitTHC() async {
    if (isLoadingSubmit.value) return;

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (selectedManifests.isEmpty) {
      TmsToast.msg("Please select at least one manifest");
      return;
    }

    var isMarket = selectedVendorType.value?.vendorType_Code == "XX";

    if (selectedVendor.value == null) {
      TmsToast.msg("Please select a vendor");
      return;
    }

    if (!isMarket) {
      if (selectedVehicle.value == null) {
        TmsToast.msg("Please select a vehicle");
        return;
      }
    } else {
      if (manualVehicleNoController.text.isEmpty) {
        TmsToast.msg("Please enter vehicle number");
        return;
      }
    }

    if (selectedVendorType.value?.vendorType.toUpperCase() == "OWN" && tripsheetNo.value.isEmpty) {
      TmsToast.msg("Tripsheet No is required for OWN vehicles");
      return;
    }

    if (driverNameController.text.isEmpty) {
      TmsToast.msg("Please enter driver name");
      return;
    }

    if (mobileNoController.text.isEmpty) {
      TmsToast.msg("Please enter mobile number");
      return;
    }

    if (loadingSupervisorController.text.isEmpty) {
      TmsToast.msg("Please enter loading supervisor");
      return;
    }

    isLoadingSubmit.value = true;
    try {
      // Date Formatter Helpers
      String toIso8601(String dateStr) {
        try {
          DateTime date = DateFormat('dd MMMM yyyy').parse(dateStr);
          return "${DateFormat('yyyy-MM-ddTHH:mm:ss.SSS').format(date)}Z";
        } catch (e) {
          return "";
        }
      }

      String toDdMmmYyyy(String? dateStr) {
        if (dateStr == null || dateStr.isEmpty || dateStr == "null") return "";
        try {
          // Try multiple common formats
          DateTime date;
          if (dateStr.contains("-")) {
            date = DateFormat('yyyy-MM-dd').parse(dateStr.split("T").first);
          } else if (dateStr.contains("/")) {
            date = DateFormat('dd/MM/yyyy').parse(dateStr);
          } else {
            return dateStr;
          }
          return DateFormat('dd MMM yyyy').format(date);
        } catch (e) {
          return dateStr;
        }
      }

      String toDdMmYyyy(String dateStr) {
        try {
          DateTime date = DateFormat('dd MMMM yyyy').parse(dateStr);
          return DateFormat('dd/MM/yyyy').format(date);
        } catch (e) {
          return dateStr;
        }
      }

      String toDdMmmYyyySubmit(String dateStr) {
        try {
          DateTime date = DateFormat('dd MMMM yyyy').parse(dateStr);
          return DateFormat('dd MMM yyyy').format(date);
        } catch (e) {
          return dateStr;
        }
      }

      String apiFormattedDate = toIso8601(thcDateController.text);
      String manifestDateFormat = toDdMmYyyy(thcDateController.text);
      String actualDeptDateFormat = toDdMmmYyyySubmit(thcDateController.text);
      String currentTime = DateFormat('HH:mm:ss').format(DateTime.now());

      // Parse hubs from Route Name (Format: CODE:HUB1-HUB2-HUB3...)
      String fullRouteName = selectedRoute.value?.myRouteName ?? "";
      List<String> hubs = [];
      if (fullRouteName.contains(":")) {
        String hubString = fullRouteName.split(":").last;
        hubs = hubString.split("-");
      }

      // Skip the first hub (source) to get destination hubs
      List<String> destinations = hubs.length > 1 ? hubs.sublist(1) : hubs;
      String nextHub = destinations.isNotEmpty ? destinations.first : "";
      String lastHub = destinations.isNotEmpty ? destinations.last : "";

      int totalPkgs = selectedManifests.fold(0, (sum, m) => sum + m.totLoadPkgs);
      double totalWt = selectedManifests.fold(0.0, (sum, m) => sum + m.totLoadActwt);
      int totalDkt = selectedManifests.fold(0, (sum, m) => sum + m.totDkt);

      List<TcListItem> tcList = selectedManifests.map((m) {
        // Extract hubs from each manifest's individual route name
        String mRouteName = m.myRouteName;
        List<String> mHubs = [];
        if (mRouteName.contains(":")) {
          mHubs = mRouteName.split(":").last.split("-");
        } else {
          mHubs = mRouteName.split("-");
        }

        String mFirstHub = mHubs.isNotEmpty ? mHubs[0] : "";
        List<String> mDestinations = mHubs.length > 1 ? mHubs.sublist(1) : mHubs;
        String mNextHub = mDestinations.isNotEmpty ? mDestinations.first : "";

        return TcListItem(
          tcno: m.tcno,
          totaLDockets: m.totDkt.toString(),
          loadpkgsno: m.packages.split('/').first,
          loadactuwt: m.weight.split('/').first,
          loadcftwt: m.weight.split('/').first,
          sourceHub: mFirstHub,
          toHubNext: mNextHub,
          thcdt: manifestDateFormat,
          routeCode: selectedRoute.value?.myRouteCode ?? "",
          routeName: mRouteName.contains(":") ? mRouteName.split(":").last : mRouteName,
          vehicleNo: isMarket ? manualVehicleNoController.text : (selectedVehicle.value?.vehno ?? ""),
          actualDeptDate: actualDeptDateFormat,
          actualDeptTime: currentTime,
          pkgsno: m.packages.split('/').first,
          actuwt: m.weight.split('/').first,
        );
      }).toList();

      var request = PrepareTHCFullRequest(
        mandocno: "",
        docdt: apiFormattedDate,
        actualDeptDateTime: apiFormattedDate,
        toHubLast: lastHub,
        toHubNext: nextHub,
        loader: Pref().getUserId(),
        routeMode: "S",
        routeCode: selectedRoute.value?.myRouteCode ?? "",
        routeName: fullRouteName.contains(":") ? fullRouteName.split(":").last : fullRouteName,
        seal: "",
        outRemark: "",
        tripsheetno: tripsheetNo.value,
        toTLoadPkgs: totalPkgs,
        toTLoadActwt: totalWt,
        toTDkt: totalDkt,
        vendorcode: selectedVendor.value?.vendor_Code ?? "",
        vendorname: selectedVendor.value?.vendor_Name ?? "",
        panNo: "",
        isAttechedVendor: selectedVendorType.value?.vendorType_Code == "02",
        isContractualVendor: selectedVendorType.value?.vendorType_Code == "01",
        vehicleNo: isMarket ? manualVehicleNoController.text : (selectedVehicle.value?.vehno ?? ""),
        vehicleType: vehicleDetails.value?.vehicle_Type ?? "",
        ftltyPe: vehicleDetails.value?.ftltyPe ?? "",
        ismktVeh: isMarket ? "Y" : "N",
        engineNo: vehicleDetails.value?.engineNo ?? "",
        chasisNo: vehicleDetails.value?.chasisNo ?? "",
        rcBookNo: vehicleDetails.value?.rcBookNo ?? "",
        registrationDt: toDdMmmYyyy(vehicleDetails.value?.registrationDt), 
        vehprmdt: toDdMmmYyyy(vehicleDetails.value?.vehprmdt),
        insuranceValDt: toDdMmmYyyy(vehicleDetails.value?.insuranceValDt), 
        fitnessValDt: toDdMmmYyyy(vehicleDetails.value?.fitnessValDt),
        capacity: vehicleDetails.value?.capacity ?? 0,
        wtloaded: totalWt,
        usedcapacity: vehicleDetails.value?.usedcapacity ?? 0,
        ovleDYn: totalWt > (vehicleDetails.value?.capacity ?? 0) ? "Y" : "N",
        startKm: vehicleDetails.value?.startKM ?? 0,
        driverName: driverNameController.text,
        licenseNo: driverDetails.value?.license_No ?? "",
        issueByRto: driverDetails.value?.issue_By_RTO ?? "",
        valdityDate: driverDetails.value?.valdity_date ?? "",
        mobileno: mobileNoController.text,
        advloc: Pref().getBaseLocation(),
        balloc: Pref().getBaseLocation(),
        balamtbrcd: Pref().getBaseLocation(),
        fromCity: "",
        toCity: "",
        isBcProcess: "N",
        baseUserName: Pref().getUserId(),
        baseCompanyCode: Pref().getCompanyCode(),
        baseLocationCode: Pref().getBaseLocation(),
        baseFinYear: Pref().getFinYear(),
        docType: "THC",
        schG01: 0,
        schG02: 0,
        schG03: 0,
        schG04: 0,
        tcList: tcList,
      );

      prepareTHCFullRequestToJson(request);

      var response = await WebService.tmsPostRequest(
        url: ApiService.prepareTHCFull,
        body: prepareTHCFullRequestToJson(request),
      );

      if (response.statusCode == 200) {
        var resData = jsonDecode(response.data);
        if (resData['status'] == 200 || resData['statusCode'] == 200) {
          String thcNo = resData['data'] ?? "";
          TmsAlertDialog(
            context: Get.context!,
            title: "THC Prepared Successfully",
            description: "THC No: $thcNo",
            onTapText: "OK",
            buttonSize: const Size(100, 40),
            isShowImage: true,
            isPartBShow: true,
            partBTap: () {
              updatePartBApi(context: Get.context!, docNo: thcNo);
            },
            onPressed: () {
              Get.back();
              Get.back();
            },
          );
        } else {
          TmsToast.msg(resData['message'] ?? "Failed to prepare THC");
        }
      } else {
        TmsToast.msg("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      TmsToast.msg("Error preparing THC: $e");
    } finally {
      isLoadingSubmit.value = false;
    }
  }

  void toggleManifestSelection(AvailableMFItem manifest) {
    if (selectedManifests.contains(manifest)) {
      selectedManifests.remove(manifest);
    } else {
      selectedManifests.add(manifest);
    }
  }

  void selectAllManifests(bool select) {
    if (select) {
      selectedManifests.assignAll(availableManifests);
    } else {
      selectedManifests.clear();
    }
  }

  bool get isAllSelected =>
      availableManifests.isNotEmpty &&
      selectedManifests.length == availableManifests.length;

  Future<void> updatePartBApi({required BuildContext context, required String docNo}) async {
    appLoader.show();
    final url = "${ApiService.updatePartB}?DocNo=$docNo&BaseCompanyCode=${Pref().getCompanyCode()}";
    try {
      final response = await WebService.tmsPostRequest(url: url, body: "");
      appLoader.hide();
      if (response.statusCode == 200) {
        List<UpdatePartBResponse> resList = updatePartBResponseFromJson(response.data);
        if (resList.isNotEmpty) {
          showPartBDetailsDialog(context, resList, docNo);
        } else {
          TmsToast.msg("ewaybill no in this docket type");
        }
      } else {
        TmsToast.msg("Part B Error: ${response.statusMessage}");
      }
    } catch (e) {
      appLoader.hide();
      TmsToast.msg("ewaybill no in this docket type");
    }
  }

  void showPartBDetailsDialog(BuildContext context, List<UpdatePartBResponse> details, String docNo) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: const BoxDecoration(
                color: Color(0xff232F34),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Part B Details", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  InkWell(onTap: () => Get.back(), child: const Icon(Icons.close, color: Colors.white)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: Get.height * 0.4),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: details.length,
                        itemBuilder: (context, index) {
                          final item = details[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.withOpacity(0.3)),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TmsRichText(
                                  text: "EWayBill: ",
                                  richText: item.ewayBillNo,
                                  color: const Color(0xff232F34),
                                  fontWeight: FontWeight.bold,
                                ),
                                const SizedBox(height: 4),
                                TmsRichText(text: "Vehicle: ", richText: item.vehicleNo, color: Colors.grey),
                                TmsRichText(text: "Status: ", richText: item.errorMsg, color: Colors.green),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TmsButton(
                    text: "Generate Consolidated",
                    size: const Size(double.infinity, 45),
                    onPressed: () {
                      Get.back();
                      generateConsolidatedEWayBillsApi(context: context, docNo: docNo);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> generateConsolidatedEWayBillsApi({required BuildContext context, required String docNo}) async {
    appLoader.show();
    final url = "${ApiService.generateConsolidatedEWayBills}?DocNo=$docNo&BaseCompanyCode=${Pref().getCompanyCode()}";
    try {
      final response = await WebService.tmsPostRequest(url: url, body: "");
      appLoader.hide();
      if (response.statusCode == 200) {
        GenerateConsolidatedResponse res = generateConsolidatedResponseFromJson(response.data);
        if (res.status == 200) {
          TmsToast.msg("Done partB");
          showConsolidatedDialog(context, res);
        } else {
          TmsToast.msg(res.message);
        }
      } else {
        TmsToast.msg("Consolidated Error: ${response.statusMessage}");
      }
    } catch (e) {
      appLoader.hide();
      TmsToast.msg("Error generating consolidated EWay Bills");
    }
  }

  void showConsolidatedDialog(BuildContext context, GenerateConsolidatedResponse res) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: const BoxDecoration(
                color: Color(0xff232F34),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
              ),
              child: const Center(
                child: Text("Consolidated EWay Bills", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  HugeIcon(icon: HugeIcons.strokeRoundedCheckmarkCircle01, color: Colors.green, size: 50),
                  const SizedBox(height: 15),
                  const Text("Done partB", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 20),
                  if (res.data.groups.isNotEmpty) ...{
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          TmsRichText(text: "Consolidated No: ", richText: res.data.groups[0].cEwaybillNo, color: const Color(0xff232F34)),
                          const SizedBox(height: 5),
                          TmsRichText(text: "Valid Upto: ", richText: res.data.groups[0].cEwaybillVldt, color: Colors.grey, fontSize1: 12),
                        ],
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text("EWay Bills included:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ),
                    const SizedBox(height: 8),
                    ...res.data.groups[0].ewayBillNumbers.map((no) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, size: 16, color: Colors.green),
                          const SizedBox(width: 8),
                          Text(no, style: const TextStyle(fontSize: 13)),
                        ],
                      ),
                    )).toList(),
                  },
                  const SizedBox(height: 25),
                  TmsButton(
                    text: "OK",
                    size: const Size(double.infinity, 45),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
