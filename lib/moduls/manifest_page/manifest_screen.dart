// ignore_for_file: must_be_immutable

import 'package:btcpl/moduls/manifest_page/sub_widget/manifest_scan_dialog.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../app_routes.dart';
import '../../utils/pref.dart';
import '../../widgets/app_size.dart';
import '../../widgets/custom_dropdown_search.dart';
import '../../widgets/dashboard_widgets/custom_drawer.dart';
import '../../widgets/manifest_widgets/custom_alertdialog.dart';
import '../../widgets/tms_button.dart';
import '../../widgets/tms_normaltext.dart';
import '../../widgets/tost.dart';
import 'manifest_controller.dart';

class ManifestScreen extends StatefulWidget {
  ManifestScreen({Key? key}) : super(key: key);

  @override
  State<ManifestScreen> createState() => _ManifestScreenState();
}

class _ManifestScreenState extends State<ManifestScreen> {
  var mfCtrl = Get.find<ManifestController>();

  var scaffoldKeyM = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        mfCtrl.checkValidSerialNoDataList.clear();
        Get.back();
        return true;
      },
      child: SafeArea(
        child: Scaffold(
          key: scaffoldKeyM,
          appBar: AppBar(
            leading: IconButton(
                onPressed: () {
                  mfCtrl.checkValidSerialNoDataList.clear();
                  Get.back();
                },
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                )),
            backgroundColor: Color(0xff232F34),
            centerTitle: true,
            title: TmsText(
              text: 'Manifest',
              fontSize: 18,
              color: Colors.white,
            ),
            actions: [
              InkWell(
                onTap: () async {
                  if (Pref().getBaseLocation().isEmpty || Pref().getNextLocation().isEmpty) {
                    mflocAlertDialog(
                        context: context,
                        title: 'Warning',
                        description: 'Please Select Location',
                        onTap: () {
                          Get.back();
                        },
                        onTapText: 'OK');
                  } else {
                    Get.toNamed(AppRoutes.qRScanScreen);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(
                    Icons.document_scanner_outlined,
                    size: 30,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 5,
                        ),
                        TmsText(
                          text: 'From',
                          fontSize: 14,
                          color: Color(0xff646D72),
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        if (Pref().getBranchCode() == 'HQTR')
                          Obx(
                            () => Dropdown(
                                height: 25.0.obs,
                                icon: const HugeIcon(
                                  icon: HugeIcons.strokeRoundedLocation01,
                                  color: Color(0xff232F34),
                                  size: 25,
                                ),
                                enabled: true.obs,
                                isSize: false,
                                text: Pref().getBaseLocation().isEmpty
                                    ? '  Select Location '.obs
                                    : '  ${Pref().getBaseLocation()}'.obs,
                                list: ctrl.location
                                    .map((element) => '${element.locCode} - ${element.locName}')
                                    .toList(),
                                onChanged: (value) async {
                                  await ctrl.getLocationCode(value!);
                                }),
                          )
                        else
                          Container(
                            alignment: Alignment.center,
                            height: AppSize.size(context).height * 0.07,
                            // width: AppSize.size(context).width * 0.75,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: const Color(0xFFE9ECEF),
                            ),
                            child: DropdownSearch(
                              selectedItem: Pref().getBranchCode(),
                              enabled: false,
                              items: [Pref().getBranchCode()],
                              dropdownDecoratorProps: DropDownDecoratorProps(
                                dropdownSearchDecoration: InputDecoration(
                                  prefix: const Icon(
                                    Icons.location_on_outlined,
                                    color: Color(0xFF023E8A),
                                    size: 25,
                                  ),
                                  border: InputBorder.none,
                                  hintText: Pref().getBranchCode(),
                                ),
                              ),
                            ),
                          ),
                        SizedBox(
                          height: 5,
                        ),
                        TmsText(
                          text: 'To',
                          fontSize: 14,
                          color: Color(0xff646D72),
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Obx(
                          () => Dropdown(
                            height: 25.0.obs,
                            icon: const HugeIcon(
                              icon: HugeIcons.strokeRoundedNote01,
                              color: Color(0xff232F34),
                              size: 25,
                            ),
                            enabled: true.obs,
                            isSize: false,
                            text: Pref().getNextLocation().isEmpty
                                ? '  Select To Location '.obs
                                : '  ${Pref().getNextLocation()}'.obs,
                            list: ctrl.location
                                .map((element) => '${element.locCode} - ${element.locName}')
                                .toList(),
                            onChanged: (value) async {
                              await Pref().saveNextLocation(val: mfCtrl.LocationName(value));
                              print('=====${Pref().getNextLocation()}');
                              // mfCtrl.hideTextFocus.requestFocus();
                              mfCtrl.scanFocusNode.requestFocus();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.withOpacity(0.5), width: 1),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Obx(
                        () => TextFormField(
                          controller: mfCtrl.manifestScanController,
                          focusNode: mfCtrl.scanFocusNode,
                          decoration: InputDecoration(
                            hintText: 'Scan or Enter Docket/Serial No.',
                            border: InputBorder.none,
                            prefixIcon: const Icon(Icons.qr_code_scanner, color: Color(0xff232F34)),
                            suffixIcon: mfCtrl.searchText.value.isNotEmpty
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.clear, color: Colors.grey),
                                        onPressed: () {
                                          mfCtrl.manifestScanController.clear();
                                          mfCtrl.onScanChanged(context, "");
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.search, color: Color(0xff232F34)),
                                        onPressed: () {
                                          if (mfCtrl.manifestScanController.text.trim().isNotEmpty) {
                                            mfCtrl.checkScanResult(context, mfCtrl.manifestScanController.text.trim());
                                          }
                                        },
                                      ),
                                    ],
                                  )
                                : null,
                          ),
                          onChanged: (value) {
                            mfCtrl.onScanChanged(context, value);
                          },
                          onFieldSubmitted: (value) {
                            if (value.trim().isNotEmpty) {
                              mfCtrl.checkScanResult(context, value.trim());
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Obx(() => mfCtrl.filteredList.isNotEmpty
                      ? ListView.builder(
                          itemCount: mfCtrl.filteredList.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (BuildContext context, int index) {
                            String lastScan = mfCtrl.lastScanNo(index);
                            return GestureDetector(
                              onTap: () {
                                if (mfCtrl.filteredList[index].bcserials != null &&
                                    mfCtrl.filteredList[index].bcserials!.isNotEmpty) {
                                  ManifestScanDialog(
                                      context, mfCtrl.filteredList[index].bcserials);
                                } else {
                                  TmsToast.msg("No box details available for this docket");
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: Colors.white,
                                    border:
                                        Border.all(color: Colors.grey.withOpacity(0.5), width: 1),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            TmsText(
                                              text:
                                                  mfCtrl.filteredList[index].dockno!,
                                              fontSize: 15,
                                            ),
                                            TmsManifestView(
                                                color: Color(0xff646D72),
                                                text:
                                                    "${mfCtrl.filteredList[index].docketDate}",
                                                icon: HugeIcons.strokeRoundedCalendar03,
                                                height: 25),
                                          ],
                                        ),
                                        TmsManifestView(
                                            color: Color(0xff646D72),
                                            text:
                                                '${mfCtrl.countScan(index)}/${mfCtrl.filteredList[index].bcserials!.length}',
                                            icon: HugeIcons.strokeRoundedPackage,
                                            height: 25),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        )
                      : SizedBox()),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Obx(() => mfCtrl.checkValidSerialNoDataList.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TmsButton(
                    text: 'Submit',
                    onPressed: () {
                      print('------${Pref().getNextLocation()}');
                      print('------${Pref().getBaseLocation()}');
                      Pref().getBaseLocation().isNotEmpty
                          ? Pref().getNextLocation().isNotEmpty
                              ? Pref().getNextLocation() != Pref().getBaseLocation()
                                  ? mfAlertDialog(
                                      context: context,
                                      title: 'Create Manifest',
                                      description: 'Are you sure, do you want to Create Manifest ?',
                                      cancelOnTap: () {
                                        Get.back();
                                      },
                                      onTap: () async {
                                        mfCtrl.docketManifestAdd();
                                        mfCtrl.prepareManifestSubmit();
                                        // await Pref().removeBaseLocation();
                                      },
                                      onTapText: 'Create',
                                    )
                                  : TmsToast.msg('Both Location Same')
                              : TmsToast.msg('Select Next Location')
                          : TmsToast.msg('Select Base Location');
                    },
                    size: const Size(double.infinity, 40),
                  ),
                )
              : const SizedBox()),
        ),
      ),
    );
  }

  TmsManifestView(
      {required String text, required List<List<dynamic>> icon, required double height, required Color color}) {
    return Row(
      children: [
        HugeIcon(
          icon: icon,
          color: Color(0xff232F34),
          size: height,
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: TmsText(
            text: text,
            color: color,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
