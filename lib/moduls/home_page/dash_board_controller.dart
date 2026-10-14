import 'dart:convert';

import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart' hide Response;
import 'package:get/get.dart';
import '../../app_routes.dart';
import '../../environments .dart';
import '../../model/dash_board_model/location_master.dart';
import '../../model/dash_board_model/company_model.dart';
import '../../model/docket_model/docket.dart';
import '../../model/docket_model/docket_credential.dart';
import '../../model/method_channel_model/method_channel.dart';
import '../../model/login_model/menu_access_model.dart';
import '../../utils/logging.dart';
import '../../utils/pref.dart';
import '../../utils/tmsapi_method.dart';
import '../../utils/tmsapp_api.dart';
import '../manifest_page/manifest_controller.dart';

class DashBoardController extends GetxController {
  RxList<LocationList> location = <LocationList>[].obs;
  RxList<CompanyList> companies = <CompanyList>[].obs;
  RxString selectedCompanyName = ''.obs;
  TextEditingController docketNumber = TextEditingController();
  TextEditingController thcNumber = TextEditingController();
  TextEditingController podNumber = TextEditingController();
  TextEditingController trackingNumber = TextEditingController();
  ManifestController manifestController = Get.put(ManifestController());
  MethodChannel channel = MethodChannel("tms.com/method");
  Map<String, dynamic> Scheduler = {
    "token": Pref().getToken(),
    "attendance_id": Pref().getAttendanceId(),
    "user_id": Pref().getUserId(),
  };

  final log = logger;
  var filteredDashBoardList = <String>[].obs;

  @override
  void onInit() async {
    await getCompanyApi();
    await locationMasterDataApi();
    await fetchMenuAccess();
    if (!(Pref().getBranchCode() == 'HQTR')) {
      Pref().saveBaseLocation(val: Pref().getBranchCode());
    }
    super.onInit();
  }

  Future<void> getCompanyApi() async {
    try {
      final dio.Response response = await WebService.tmsPostRequest(url: ApiService.getCompany, body: "");
      if (response.statusCode == 200) {
        GetCompanyModel companyModel = getCompanyModelFromJson(response.data);
        companies.assignAll(companyModel.data);
        
        // If there's a saved company code, set the initial selected company name
        String savedCompanyCode = Pref().getCompanyCode();
        if (savedCompanyCode.isNotEmpty) {
          for (var company in companies) {
            if (company.companyCode == savedCompanyCode) {
              selectedCompanyName.value = company.companyName;
              break;
            }
          }
        }
      }
    } catch (e) {
      WebService.logger.e("Error fetching companies", error: e);
    }
  }

  Future<void> fetchMenuAccess() async {
    try {
      var body = jsonEncode({"userID": Pref().getUserId()});
      WebService.logger.i("Fetching Menu Access with body: $body");

      final dio.Response response = await WebService.tmsPostRequest(
        url: ApiService.menuAccessDetails,
        body: body,
      );

      if (response.statusCode == 200) {
        WebService.logger.d("Menu Access Response: ${response.data}");
        var res = menuAccessResponseFromJson(response.data);
        if (res.status == 200) {
          await Pref().saveMenuAccess(val: response.data);
          updateFilteredDashboard(res.data);
        }
      }
    } catch (e) {
      WebService.logger.e("Error fetching menu access", error: e);
      // Fallback to local storage if API fails
      String savedAccess = Pref().getMenuAccess();
      if (savedAccess.isNotEmpty) {
        var res = menuAccessResponseFromJson(savedAccess);
        updateFilteredDashboard(res.data);
      } else {
        // If no saved access, show default or empty
        filteredDashBoardList.assignAll(AppEnvironments.dashBordList);
      }
    }
  }

  void updateFilteredDashboard(List<MenuAccessItem> accessList) {
    Map<String, String> menuMapping = {
      "Quick Docket": "quickDocket",
      "GCN": "gcn",
      "Manifest": "manifest",
      "Arrival": "arrival",
      "Stock Update": "stockUpdate",
      "DRS Update": "drsUpdate",
      "POD": "pod",
      "UnloadingSheet": "unloadingSheet",
      "Attendance": "attendance",
      "Tracking": "tracking",
      "OutwardScan": "manifest", // Mapping OutwardScan to manifest as well
      "THC Generate": "thc",
      "DRS Generate": "drsGenerate",
      "THC Departure": "thcDeparture",
      "Thc Departure": "thcDeparture",
      "THCDeparture": "thcDeparture",
    };

    List<String> allowedMenus = [];
    for (var access in accessList) {
      if (access.hasAccess) {
        String? key = menuMapping[access.menuName];
        if (key != null) {
          allowedMenus.add(key);
        }
      }
    }

    // Always include some menus if they are not in the API but should be shown
    // or keep the order from AppEnvironments.dashBordList
    List<String> result = [];
    for (var original in AppEnvironments.dashBordList) {
      if (allowedMenus.contains(original) || original == 'thcDeparture') {
        result.add(original);
      }
    }
    
    // If no rights found, maybe show all or some default (to avoid empty screen if API is wrong)
    if (result.isEmpty && accessList.isNotEmpty) {
       // logic if needed
    } else if (accessList.isEmpty) {
       result = AppEnvironments.dashBordList;
    }

    filteredDashBoardList.assignAll(result);
  }

  Future<dynamic> setScheduler() async {
    ///{required SchedulerModel schedulerModel}
    print("#######################################${Scheduler}^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^");
    await channel.invokeListMethod(
      "tms.com/method/schedule",
        Scheduler
    );
  }




  Future<void> getLocationCode(String value) async {
    String locationName = value;
    String locationCode = locationName.split("-")[0].replaceAll(" ", '');

    await Pref().saveBaseLocation(val: locationCode);
    location.refresh();
  }

  Future<void> getNextLocationCode(String value) async {
    String locationName = value;
    String locationCode = locationName.split("-")[0].replaceAll(" ", '');

    await Pref().saveNextLocation(val: locationCode);
    location.refresh();
  }



  /// location master data
  Future<void> locationMasterDataApi() async {
    try {
      final dio.Response response =
          await WebService.tmsGetRequest(ApiService.getLocationMasterData);
      if (response.statusCode == 200) {
        dynamic responseData = response.data;
        GetLocationMasterData getLocationMasterData =
            await getLocationMasterDataFromJson(responseData);
        location.value = getLocationMasterData.data;
      } else {
        if (response.statusCode == 401) {
          // tokenExpire();
        } else {
          print('${response.statusCode} : ${response.data.toString()}');
        }
      }
    } catch (error) {
      print(error);
    }
  }

  /// docket detail
  Future<DocketDetail?> docketApi({required String docketNumbers}) async {
    final dio.Response response = await WebService.tmsPostRequest(
      url: ApiService.getBarCodePrintByGCN,
      body: docketNoToJson(
        DocketNo(
          dockno: docketNumbers.isEmpty ? docketNumber.text : docketNumbers,
        ),
      ),
    );
    try {
      return docketDetailFromJson(response.data);
    } catch (err) {
      print(err);
      return null;
    }
  }

  ///log out
  logoutDialog() {
    Get.defaultDialog(
      onCancel: () {
        Get.back();
      },
      onConfirm: () async {
        Future.delayed(const Duration(seconds: 0), () async {
          await Pref().logout();
          Get.offAllNamed(AppRoutes.loginScreen);
        });
      },
      title: "LogOut",
      middleText: "Are you sure you want to logout.?",
      backgroundColor: Colors.black,
      titleStyle: const TextStyle(color: Colors.white),
      middleTextStyle: const TextStyle(color: Colors.white),
    );
  }
}
