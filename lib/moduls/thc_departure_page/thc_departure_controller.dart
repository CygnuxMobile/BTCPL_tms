import 'dart:convert';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../app_routes.dart';
import '../../model/thc_departure_model/thc_departure_detail_model.dart';
import '../../model/thc_departure_model/thc_departure_list_model.dart';
import '../../model/thc_departure_model/thc_departure_submit_model.dart';
import '../../utils/pref.dart';
import '../../utils/tmsapi_method.dart';
import '../../utils/tmsapp_api.dart';
import '../../widgets/tost.dart';

class THCDepartureController extends GetxController {
  // List & Search Filters
  TextEditingController fromDateController = TextEditingController();
  TextEditingController toDateController = TextEditingController();
  TextEditingController searchThcController = TextEditingController();

  RxString fromDateStr = ''.obs;
  RxString toDateStr = ''.obs;
  RxString searchThcText = ''.obs;

  // List Observables
  RxList<ThcDepartureItem> thcDepartureList = <ThcDepartureItem>[].obs;
  RxList<ThcDepartureItem> filteredThcDepartureList = <ThcDepartureItem>[].obs;
  RxBool isLoadingList = false.obs;
  RxBool isLoadingDetails = false.obs;
  RxBool isLoadingSubmit = false.obs;

  // Selected THC Detail
  Rx<ThcDepartureDetailData?> selectedThcDetail = Rx<ThcDepartureDetailData?>(null);

  // Form Controllers for Departure Submit Screen
  final formKey = GlobalKey<FormState>();
  TextEditingController thcNoController = TextEditingController();
  TextEditingController thcDateController = TextEditingController();
  TextEditingController routeController = TextEditingController();
  TextEditingController vehNoController = TextEditingController();
  TextEditingController ataController = TextEditingController();
  TextEditingController etdController = TextEditingController();
  TextEditingController outVfsController = TextEditingController();
  TextEditingController sealNoController = TextEditingController();
  TextEditingController atdDateController = TextEditingController();
  TextEditingController atdTimeController = TextEditingController();
  TextEditingController empCodeController = TextEditingController();
  TextEditingController outgoingRemarksController = TextEditingController();

  RxString atdDateStr = ''.obs;
  RxString atdTimeStr = ''.obs;

  DateTime selectedAtdDate = DateTime.now();
  TimeOfDay selectedAtdTime = TimeOfDay.now();

  @override
  void onInit() {
    super.onInit();
    // Default initial dates: Last 7 days
    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(const Duration(days: 7));
    fromDateController.text = DateFormat('dd MMM yyyy').format(sevenDaysAgo);
    toDateController.text = DateFormat('dd MMM yyyy').format(now);
    fromDateStr.value = fromDateController.text;
    toDateStr.value = toDateController.text;

    fetchTHCForDeparture();
  }

  /// Format date for display or API query
  String formatForApi(String dateStr) {
    for (String format in ['dd MMM yyyy', 'dd MMMM yyyy', 'yyyy-MM-dd']) {
      try {
        DateTime dt = DateFormat(format).parse(dateStr);
        return DateFormat('dd MMM yyyy').format(dt);
      } catch (_) {}
    }
    return dateStr;
  }

  /// Fetch THC list for departure
  Future<void> fetchTHCForDeparture({bool showLoading = true}) async {
    String baseLocation = Pref().getBaseLocation();
    String companyCode = Pref().getCompanyCode();

    if (baseLocation.isEmpty) {
      TmsToast.msg('Please select Location from Dashboard');
      return;
    }

    if (showLoading) {
      isLoadingList.value = true;
    }

    try {
      String fromDate = Uri.encodeComponent(formatForApi(fromDateController.text.trim()));
      String toDate = Uri.encodeComponent(formatForApi(toDateController.text.trim()));
      String brcd = Uri.encodeComponent(baseLocation);
      String compCode = Uri.encodeComponent(companyCode.isNotEmpty ? companyCode : 'C003');

      String url = '${ApiService.getTHCForDeparture}?brcd=$brcd&FromDate=$fromDate&ToDate=$toDate&Company_Code=$compCode';
      WebService.logger.i("Fetching THC Departure List: $url");

      final dio.Response response = await WebService.tmsGetRequest(url);

      if (response.statusCode == 200) {
        ThcDepartureListModel model = thcDepartureListModelFromJson(response.data.toString());
        thcDepartureList.assignAll(model.data ?? []);
        filterList(searchThcController.text);
      } else {
        TmsToast.msg('Failed to load THC departure list (${response.statusCode})');
      }
    } catch (e) {
      WebService.logger.e("Error in fetchTHCForDeparture", error: e);
      TmsToast.msg('Error loading THC departures: $e');
    } finally {
      isLoadingList.value = false;
    }
  }

  /// Filter THC List by Search Query
  void filterList(String query) {
    searchThcText.value = query;
    if (query.trim().isEmpty) {
      filteredThcDepartureList.assignAll(thcDepartureList);
    } else {
      filteredThcDepartureList.assignAll(
        thcDepartureList.where(
          (item) =>
              (item.thcno?.toLowerCase().contains(query.toLowerCase()) ?? false) ||
              (item.thcbr?.toLowerCase().contains(query.toLowerCase()) ?? false),
        ),
      );
    }
  }

  /// Fetch THC Details for Departure and Navigate to Submit Screen
  Future<void> fetchTHCDetailsAndOpenSubmit(String thcNo) async {
    String baseLocation = Pref().getBaseLocation();
    if (baseLocation.isEmpty) {
      TmsToast.msg('Location not found');
      return;
    }

    isLoadingDetails.value = true;
    try {
      String encodedThcNo = Uri.encodeComponent(thcNo);
      String encodedBrcd = Uri.encodeComponent(baseLocation);
      String url = '${ApiService.getTHCdetailsForDeparture}?thcnoumber=$encodedThcNo&brcd=$encodedBrcd';

      WebService.logger.i("Fetching THC Details: $url");
      final dio.Response response = await WebService.tmsGetRequest(url);

      if (response.statusCode == 200) {
        ThcDepartureDetailModel model = thcDepartureDetailModelFromJson(response.data.toString());
        if (model.data != null && model.data!.isNotEmpty) {
          selectedThcDetail.value = model.data!.first;
          _populateFormFields(selectedThcDetail.value!);
          Get.toNamed(AppRoutes.thcDepartureSubmitScreen);
        } else {
          TmsToast.msg('No detail found for THC: $thcNo');
        }
      } else {
        TmsToast.msg('Failed to get THC details (${response.statusCode})');
      }
    } catch (e) {
      WebService.logger.e("Error fetching THC details", error: e);
      TmsToast.msg('Error fetching THC details: $e');
    } finally {
      isLoadingDetails.value = false;
    }
  }

  /// Populate Form Fields
  void _populateFormFields(ThcDepartureDetailData data) {
    thcNoController.text = data.thcno ?? '';
    
    // Format THC Date
    if (data.thcdt != null && data.thcdt!.isNotEmpty) {
      try {
        DateTime dt = DateTime.parse(data.thcdt!);
        thcDateController.text = DateFormat('dd MMM yyyy').format(dt);
      } catch (_) {
        thcDateController.text = data.thcdt ?? '';
      }
    } else {
      thcDateController.text = '';
    }

    routeController.text = data.route ?? '';
    vehNoController.text = data.vehno ?? '';

    // ATA
    if (data.ata != null && data.ata!.isNotEmpty) {
      try {
        DateTime dt = DateTime.parse(data.ata!);
        ataController.text = '${DateFormat('dd MMM yyyy hh:mm a').format(dt)} At ${data.sourceHb ?? Pref().getBaseLocation()}';
      } catch (_) {
        ataController.text = '${data.ata} At ${data.sourceHb ?? Pref().getBaseLocation()}';
      }
    } else {
      ataController.text = '';
    }

    // ETD
    if (data.etd != null && data.etd!.isNotEmpty) {
      try {
        DateTime dt = DateTime.parse(data.etd!);
        etdController.text = '${DateFormat('dd MMM yyyy hh:mm a').format(dt)} To ${data.toBhCode ?? Pref().getBaseLocation()}';
      } catch (_) {
        etdController.text = '${data.etd} To ${data.toBhCode ?? Pref().getBaseLocation()}';
      }
    } else {
      etdController.text = '';
    }

    outVfsController.text = '';
    sealNoController.text = (data.sealnoIn != null && data.sealnoIn!.isNotEmpty) ? data.sealnoIn! : 'OPEN BODY';

    // ATD default to current DateTime
    selectedAtdDate = DateTime.now();
    selectedAtdTime = TimeOfDay.now();
    atdDateController.text = DateFormat('dd MMM yyyy').format(selectedAtdDate);
    atdTimeController.text = DateFormat('hh:mm a').format(selectedAtdDate);
    atdDateStr.value = atdDateController.text;
    atdTimeStr.value = atdTimeController.text;

    // Emp. Code
    empCodeController.text = Pref().getUserId().isNotEmpty ? Pref().getUserId() : 'CYGNUSTEAM';

    // Outgoing remarks (empty by default)
    outgoingRemarksController.text = '';
  }

  /// Update ATD Date Picker
  Future<void> pickAtdDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedAtdDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      selectedAtdDate = picked;
      atdDateController.text = DateFormat('dd MMM yyyy').format(picked);
      atdDateStr.value = atdDateController.text;
    }
  }

  /// Update ATD Time Picker
  Future<void> pickAtdTime(BuildContext context) async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedAtdTime,
    );
    if (picked != null) {
      selectedAtdTime = picked;
      final now = DateTime.now();
      final dt = DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
      atdTimeController.text = DateFormat('hh:mm a').format(dt);
      atdTimeStr.value = atdTimeController.text;
    }
  }

  /// Submit THC Departure
  Future<void> submitTHCDeparture() async {
    if (formKey.currentState != null && !formKey.currentState!.validate()) {
      return;
    }

    String thcNo = thcNoController.text.trim();
    if (thcNo.isEmpty) {
      TmsToast.msg('THC Number is required');
      return;
    }

    isLoadingSubmit.value = true;
    try {
      // Build combined ATD DateTime: yyyy-MM-ddTHH:mm:ss
      final combinedDateTime = DateTime(
        selectedAtdDate.year,
        selectedAtdDate.month,
        selectedAtdDate.day,
        selectedAtdTime.hour,
        selectedAtdTime.minute,
        0,
      );
      String atdFormatted = DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(combinedDateTime);
      String deptimeFlight = DateFormat("HH:mm").format(combinedDateTime);

      String baseLocation = Pref().getBaseLocation().isNotEmpty ? Pref().getBaseLocation() : 'C003';
      String baseUserName = Pref().getUserId().isNotEmpty ? Pref().getUserId() : 'CYGNUSTEAM';

      ThcDepartureSubmitRequest request = ThcDepartureSubmitRequest(
        thcno: thcNo,
        atd: atdFormatted,
        deptimeFlight: deptimeFlight,
        sealnoIn: sealNoController.text.trim().isNotEmpty ? sealNoController.text.trim() : 'OPEN BODY',
        outRemarks: outgoingRemarksController.text.trim(),
        baseUserName: baseUserName,
        baseLocationCode: baseLocation,
      );

      String body = thcDepartureSubmitRequestToJson(request);
      WebService.logger.i("Submitting THC Departure with body: $body");

      final dio.Response response = await WebService.tmsPostRequest(
        url: ApiService.thcDepartureSubmit,
        body: body,
      );

      WebService.logger.d("THC Departure Submit Response: ${response.data}");

      if (response.statusCode == 200) {
        var responseData = response.data;
        if (responseData is String) {
          try {
            responseData = jsonDecode(responseData);
          } catch (_) {}
        }

        int? status = responseData is Map ? (responseData['status'] ?? responseData['statusCode']) : 200;
        String message = responseData is Map ? (responseData['message'] ?? 'Departure submitted successfully') : 'Departure submitted successfully';

        if (status == 200 || status == 201) {
          TmsToast.msg(message.isNotEmpty ? message : 'THC Departure Submitted Successfully');
          Get.back(); // Return to list screen
          fetchTHCForDeparture(showLoading: false); // Refresh list
        } else {
          TmsToast.msg(message.isNotEmpty ? message : 'Submission failed');
        }
      } else {
        TmsToast.msg('Submission failed with status: ${response.statusCode}');
      }
    } catch (e) {
      WebService.logger.e("Error submitting THC departure", error: e);
      TmsToast.msg('Error submitting departure: $e');
    } finally {
      isLoadingSubmit.value = false;
    }
  }

  void clearFilters() {
    searchThcController.clear();
    filterList('');
  }
}
