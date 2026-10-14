import 'package:btcpl/moduls/quick_docket_page/quick_docket_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:info_widget/info_widget.dart';
import 'package:loader_overlay/loader_overlay.dart';
import '../../utils/pref.dart';
import '../../widgets/app_size.dart';
import '../../widgets/custom_dropdown_search.dart';
import '../../widgets/tms_button.dart';
import '../../widgets/tms_normaltext.dart';
import '../../widgets/tost.dart';
import '../home_page/dash_board_controller.dart';

class QuickDocketScreen extends StatefulWidget {
  const QuickDocketScreen({super.key});

  @override
  State<QuickDocketScreen> createState() => _QuickDocketScreenState();
}

class _QuickDocketScreenState extends State<QuickDocketScreen> {
  final SizedBox _sizedBox = const SizedBox(height: 8);

  final SizedBox _sizedBox12 = const SizedBox(height: 12);

  late QuickDocketController quickDocketController;
  DashBoardController ctrl = Get.find<DashBoardController>();

  @override
  void initState() {
    super.initState();
    quickDocketController = Get.put(QuickDocketController());
    quickDocketController.originLocationRx.value = Pref().getBaseLocation();
    quickDocketController.destinationLocationRx.value = Pref().getNextLocation();
    
    if (quickDocketController.originLocationRx.value.isNotEmpty) {
      quickDocketController.getCityByLocationApi(
        locCode: quickDocketController.originLocationRx.value, 
        isFromCity: true
      );
    }
    if (quickDocketController.destinationLocationRx.value.isNotEmpty) {
      quickDocketController.getCityByLocationApi(
        locCode: quickDocketController.destinationLocationRx.value, 
        isFromCity: false
      );
    }

    quickDocketController.cityListApi();
    quickDocketController.getConsignorConsigneeList();
  }

  GlobalKey<FormState> originLocationFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> destinationLocationFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> destinationFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> fromLocationFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> cityFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> fromCityFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> transitModeFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> billingTypeFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> consignorFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> consigneeFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> noOfPkgsFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> approxWeightFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> customerFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> invoiceNoFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> eWayBillFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> eWayInvoiceValueFromKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return LoaderOverlay(
      useDefaultLoading: false,
      overlayColor: Colors.black.withOpacity(0.3),
      child: WillPopScope(
        onWillPop: () async {
          quickDocketController.ctrlClear();
          return true;
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text(
              'Quick Docket',
              style: TextStyle(color: Colors.white),
            ),
            centerTitle: true,
            backgroundColor: const Color(0xff232F34),
            elevation: 0,
            leading: IconButton(
                onPressed: () {
                  Get.back();
                  quickDocketController.ctrlClear();
                },
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                )),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: SizedBox(
                height: double.infinity,
                width: double.infinity,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sizedBox12,
                      Row(
                        children: [
                          Expanded(
                            child: noOfPackageTextField(),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: approxWeightTextField(),
                          ),
                        ],
                      ),
                      _sizedBox12,
                      eWayBillTextField(),
                      _sizedBox12,
                      Padding(
                        padding: const EdgeInsets.only(right: 10, bottom: 10),
                        child: const TmsText(text: 'Origin Location', fontSize: 12),
                      ),
                      locationDropdown(
                        context: context,
                        globalKey: originLocationFromKey,
                        selectedValueRx: quickDocketController.originLocationRx,
                        onChanged: (value) async {
                          await ctrl.getLocationCode(value);
                          String locCode = value.split("-")[0].trim();
                          quickDocketController.getCityByLocationApi(locCode: locCode, isFromCity: true);
                        },
                        validatorLabel: 'Origin Location',
                        excludeValue: quickDocketController.destinationLocationRx.value,
                        isOrigin: true,
                      ),
                      _sizedBox12,
                      Padding(
                        padding: const EdgeInsets.only(right: 10, bottom: 10),
                        child: const TmsText(text: 'Destination Location', fontSize: 12),
                      ),
                      locationDropdown(
                        context: context,
                        globalKey: destinationLocationFromKey,
                        selectedValueRx: quickDocketController.destinationLocationRx,
                        onChanged: (value) async {
                          await ctrl.getNextLocationCode(value);
                          String locCode = value.split("-")[0].trim();
                          quickDocketController.getCityByLocationApi(locCode: locCode, isFromCity: false);
                        },
                        validatorLabel: 'Destination Location',
                        excludeValue: quickDocketController.originLocationRx.value,
                        isOrigin: false,
                      ),
                      _sizedBox12,
                      Row(
                        children: [
                          const TmsText(text: 'From City', fontSize: 12),
                          Spacer(),
                        ],
                      ),
                      if (quickDocketController.isFreeText.value) ...{
                        fromLocationDropdown(context),
                      } else ...{
                        Form(
                          key: fromLocationFromKey,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: Colors.grey, width: 1),
                            ),
                            padding: const EdgeInsets.only(left: 8),
                            width: double.infinity,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: TextFormField(
                                controller: quickDocketController.fromCityController,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(RegExp(r'[A-Z ]')),
                                ],
                                onChanged: (value) {
                                  quickDocketController.fromCityController.text.trim();
                                },
                                decoration: const InputDecoration(
                                  labelText: 'Enter from city',
                                  labelStyle: TextStyle(color: Colors.black),
                                  border: InputBorder.none,
                                ),
                                keyboardType: TextInputType.text,
                                textCapitalization: TextCapitalization.characters,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Enter from city';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                        ),
                      },
                      _sizedBox,

                      Row(
                        children: [
                          const TmsText(text: 'To City', fontSize: 12),
                          Spacer(),
                          Obx(() {
                            return Checkbox(
                              value: quickDocketController.isFreeText.value,
                              onChanged: (value) {
                                setState(() {
                                  quickDocketController.isFreeText.value = value!;
                                });
                              },
                            );
                          }),
                          const Text('Multi Enter City', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                      if (quickDocketController.isFreeText.value) ...{
                        destinationLocationDropdown(context),
                      } else ...{
                        Form(
                          key: destinationFromKey,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: Colors.grey, width: 1),
                            ),
                            padding: const EdgeInsets.only(left: 8),
                            width: double.infinity,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: TextFormField(
                                controller: quickDocketController.toCityController,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(RegExp(r'[A-Z ]')),
                                ],
                                onChanged: (value) {
                                  quickDocketController.toCityController.text.trim();
                                },
                                decoration: const InputDecoration(
                                  labelText: 'Enter to city',
                                  labelStyle: TextStyle(color: Colors.black),
                                  border: InputBorder.none,
                                ),
                                keyboardType: TextInputType.text,
                                textCapitalization: TextCapitalization.characters,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Enter to city';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                        ),
                      },
                      _sizedBox,
                      const TmsText(text: 'Billing Type', fontSize: 12),
                      _sizedBox,
                      billingTypeDropdown(context),
                      _sizedBox12,
                      Row(
                        children: [
                          const TmsText(text: 'Billing Party', fontSize: 12),
                          Spacer(),
                          InfoWidget(
                            infoText:
                                "To select Billing Party first select Origin Location and Billing Type",
                            iconData: Icons.help_outline,
                            infoTextStyle: TextStyle(color: Color(0xff232F34)),
                            iconColor: Color(0xff232F34),
                          ),
                        ],
                      ),
                      _sizedBox,
                      customerDropdown(context),
                      _sizedBox12,
                      consignorDropdown(context),
                      _sizedBox12,
                      consigneeDropdown(context),
                      _sizedBox12,
                      docketNoTextField(),
                      _sizedBox12,
                      invoiceNoTextField(),
                        _sizedBox12,
                      eWayInvoiceValueTextField(),
                      _sizedBox12,
                      Obx(() {
                        if (quickDocketController.addedInvoices.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.withOpacity(0.3)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Added Invoices", style: TextStyle(fontWeight: FontWeight.bold)),
                              const Divider(),
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: quickDocketController.addedInvoices.length,
                                separatorBuilder: (context, index) => const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  var invoice = quickDocketController.addedInvoices[index];
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text("Invoice #${invoice.invno} | Value: ${invoice.eWayInvoicevalue}"),
                                    subtitle: Text("EWay Bill: ${invoice.ewbno}"),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.remove_circle, color: Colors.red),
                                      onPressed: () => quickDocketController.removeInvoice(index),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(
                        height: 30,
                      ),
                      TmsButton(
                        text: 'Submit',
                        size: Size(double.infinity, AppSize.size(context).height * 0.06),
                        onPressed: () {
                          quickDocketController.checkFiledValue(
                            context: context,
                            noOfPkgsFromKey: noOfPkgsFromKey,
                            approxWeightFromKey: approxWeightFromKey,
                            billingTypeFromKey: billingTypeFromKey,
                            cityFromKey: cityFromKey,
                            fromCityFromKey: fromCityFromKey,
                            invoiceNoFromKey: invoiceNoFromKey,
                            eWayBillFromKey: eWayBillFromKey,
                            eWayInvoiceValueFromKey: eWayInvoiceValueFromKey,
                            originLocationFromKey: originLocationFromKey,
                            destinationLocationFromKey: destinationLocationFromKey,
                            consignorFromKey: consignorFromKey,
                            consigneeFromKey: consigneeFromKey,
                            transitModeFromKey: transitModeFromKey,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  locationDropdown({
    required BuildContext context,
    required GlobalKey<FormState> globalKey,
    required RxString selectedValueRx,
    required Function(String) onChanged,
    required String validatorLabel,
    String? excludeValue,
    bool isOrigin = false,
  }) {
    if (!isOrigin || Pref().getBranchCode() == 'HQTR') {
      return Obx(
        () => Dropdown(
          height: 25.0.obs,
          icon: const HugeIcon(
            icon: HugeIcons.strokeRoundedLocation01,
            color: Color(0xff232F34),
            size: 25,
          ),
          enabled: true.obs,
          isSize: false,
          text: selectedValueRx.value.isEmpty ? '  Select Location '.obs : '  ${selectedValueRx.value}'.obs,
          selectedItem: selectedValueRx.value.isEmpty ? null : selectedValueRx,
          list: ctrl.location
              .where((element) => element.locCode != excludeValue)
              .map((element) => '${element.locCode} - ${element.locName}')
              .toList(),
          onChanged: (value) async {
            if (value != null) {
              selectedValueRx.value = value.split("-").first.trim();
              await onChanged(value);
            }
          },
          globalKey: globalKey,
          validator: (value) {
            if (selectedValueRx.value.isEmpty) {
              return 'Please Select $validatorLabel ';
            }
            return null;
          },
        ),
      );
    } else {
      return Dropdown(
        height: 25.0.obs,
        icon: const HugeIcon(
          icon: HugeIcons.strokeRoundedLocation01,
          color: Color(0xff232F34),
          size: 25,
        ),
        enabled: false.obs,
        isSize: false,
        boxDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey, width: 1),
        ),
        text: selectedValueRx.value.isEmpty
            ? '  Select Location '.obs
            : '  ${selectedValueRx.value}'.obs,
        selectedItem: selectedValueRx.value.isEmpty ? null : selectedValueRx,
        list: [Pref().getBranchCode()],
        onChanged: (String) {},
      );
    }
  }

  fromLocationDropdown(context) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Form(
            key: fromLocationFromKey,
            child: Dropdown(
              icon: const HugeIcon(
                icon: HugeIcons.strokeRoundedNote01,
                color: Color(0xff232F34),
                size: 25,
              ),
              enabled: true.obs,
              height: 25.0.obs,
              isSize: false,
              text: quickDocketController.selectFromCity.value.isEmpty 
                  ? '  Select from city '.obs 
                  : '  ${quickDocketController.selectFromCity.value}'.obs,
              selectedItem: quickDocketController.selectFromCity.value.isEmpty 
                  ? null 
                  : quickDocketController.selectFromCity,
              list: quickDocketController.fromCityList
                  .map((element) => element.cityCode == 0 ? element.location : '${element.location} - ${element.cityCode}')
                  .toList(),
              onChanged: (value) async {
                if (value != null) {
                  String name = value.contains("-") ? value.split("-").first.trim() : value;
                  String codeStr = value.contains("-") ? value.split("-").last.trim() : "0";
                  quickDocketController.fromCityController.text = name;
                  quickDocketController.selectFromCity.value = name;
                  quickDocketController.selectFromCityCode = int.tryParse(codeStr) ?? 0;
                }
              },
              globalKey: fromCityFromKey,
              validator: (value) {
                if (quickDocketController.fromCityController.text.isEmpty) {
                  return 'Please Select from city ';
                }
                return null;
              },
            ),
          ),
          if (quickDocketController.originLocationRx.value.isEmpty)
            const Padding(
              padding: EdgeInsets.only(left: 8, top: 4),
              child: Text(
                'Warning: Please select Origin Location first',
                style: TextStyle(color: Colors.red, fontSize: 10),
              ),
            ),
        ],
      ),
    );
  }

  destinationLocationDropdown(context) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Form(
            key: destinationFromKey,
            child: Dropdown(
              icon: const HugeIcon(
                icon: HugeIcons.strokeRoundedNote01,
                color: Color(0xff232F34),
                size: 25,
              ),
              enabled: true.obs,
              height: 25.0.obs,
              isSize: false,
              text: quickDocketController.selectCity.value.isEmpty 
                  ? '  Select to city '.obs 
                  : '  ${quickDocketController.selectCity.value}'.obs,
              selectedItem: quickDocketController.selectCity.value.isEmpty 
                  ? null 
                  : quickDocketController.selectCity,
              list: quickDocketController.toCityList
                  .map((element) => element.cityCode == 0 ? element.location : '${element.location} - ${element.cityCode}')
                  .toList(),
              onChanged: (value) async {
                if (value != null) {
                  String name = value.contains("-") ? value.split("-").first.trim() : value;
                  String codeStr = value.contains("-") ? value.split("-").last.trim() : "0";
                  quickDocketController.toCityController.text = name;
                  quickDocketController.selectCity.value = name;
                  quickDocketController.selectCityCode = int.tryParse(codeStr) ?? 0;
                }
              },
              globalKey: cityFromKey,
              validator: (value) {
                if (quickDocketController.toCityController.text.isEmpty) {
                  return 'Please Select to city ';
                }
                return null;
              },
            ),
          ),
          if (quickDocketController.destinationLocationRx.value.isEmpty)
            const Padding(
              padding: EdgeInsets.only(left: 8, top: 4),
              child: Text(
                'Warning: Please select Destination Location first',
                style: TextStyle(color: Colors.red, fontSize: 10),
              ),
            ),
        ],
      ),
    );
  }

  billingTypeDropdown(context) {
    return Obx(
      () => Dropdown(
        icon: const HugeIcon(
          icon: HugeIcons.strokeRoundedCalculator,
          color: Color(0xff232F34),
          size: 30,
        ),
        height: 30.0.obs,
        enabled: true.obs,
        isSize: false,
        text: quickDocketController.billingTypeDesc.value.isEmpty 
            ? 'Select Billing Type '.obs 
            : '  ${quickDocketController.billingTypeDesc.value}'.obs,
        selectedItem: quickDocketController.billingTypeDesc.value.isEmpty 
            ? null 
            : quickDocketController.billingTypeDesc,
        list: quickDocketController.pyaBasList.map((e) => e.codeDesc).toList(),
        onChanged: (value) {
          quickDocketController.billingSelectType(value!);
          quickDocketController.custListApi();
        },
        globalKey: billingTypeFromKey,
        validator: (value) {
          if (value == null || value == '') {
            return 'Please Select  Billing Type ';
          }
          return null;
        },
      ),
    );
  }

  customerDropdown(context) {
    return Obx(
      () => InkWell(
        onTap: () {
          if (quickDocketController.billingType.isEmpty &&
              quickDocketController.originLocation.isEmpty) {
            TmsToast.msg('Please select Origin Location && Billing Type ');
          } else if (quickDocketController.billingType.isEmpty) {
            TmsToast.msg('Please select Billing Type ');
          } else if (quickDocketController.originLocation.isEmpty) {
            TmsToast.msg('Please select Origin Location Type ');
          }
        },
        child: Dropdown(
          icon: const HugeIcon(
            icon: HugeIcons.strokeRoundedInvoice,
            color: Color(0xff232F34),
            size: 28,
          ),
          height: 28.0.obs,
          enabled: (quickDocketController.customerList.isNotEmpty ? true : false).obs,
          isSize: false,
          text: quickDocketController.billingPartyNameRx.value.isEmpty 
              ? 'Select Billing Party '.obs 
              : '  ${quickDocketController.billingPartyNameRx.value}'.obs,
          selectedItem: quickDocketController.billingPartyNameRx.value.isEmpty 
              ? null 
              : quickDocketController.billingPartyNameRx,
          list: quickDocketController.customerList.map((element) => element.custnm).toList(),
          onChanged: (value) {
            quickDocketController.billingPartySelectName(value!);
          },
          globalKey: customerFromKey,
          validator: (value) {
            if (value == null || value == '') {
              return 'Please Select Billing Party ';
            }
            return null;
          },
        ),
      ),
    );
  }

  noOfPackageTextField() {
    return Form(
      key: noOfPkgsFromKey,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: Colors.grey, width: 1),
        ),
        padding: const EdgeInsets.only(left: 8),
        width: double.infinity,
        child: Row(
          children: [
            const HugeIcon(
              icon: HugeIcons.strokeRoundedPackage,
              color: Color(0xff232F34),
              size: 20,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: TextFormField(
                  autofocus: true,
                  focusNode: quickDocketController.noOfPkgsFocusNode,
                  controller: quickDocketController.noOfPackageController,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      int qty = int.parse(value);
                      if (qty < 0) {
                        quickDocketController.noOfPackageController.text = '0';
                      } else if (qty >= 1000) {
                        quickDocketController.noOfPackageController.text = '1000';
                      } else {
                        print(value);
                      }
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'No. of Package',
                    labelStyle: TextStyle(color: Colors.black),
                    border: InputBorder.none,
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter No. of Package qty';
                    }
                    return null;
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  invoiceNoTextField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey, width: 1),
      ),
      padding: const EdgeInsets.only(left: 12),
      width: double.infinity,
      child: Row(
        children: [
          const HugeIcon(
            icon: HugeIcons.strokeRoundedLicense,
            color: Color(0xff232F34),
            size: 25,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Form(
                key: invoiceNoFromKey,
                child: TextFormField(
                  controller: quickDocketController.invoiceNoController,
                  decoration: const InputDecoration(
                    labelText: ' Invoice No ',
                    labelStyle: TextStyle(color: Colors.black),
                    border: InputBorder.none,
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter Invoice Number';
                    }
                    return null;
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  relivrInvoiceNoTextField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey, width: 1),
      ),
      padding: const EdgeInsets.only(left: 12),
      width: double.infinity,
      child: Row(
        children: [
          const HugeIcon(
            icon: HugeIcons.strokeRoundedLicense,
            color: Color(0xff232F34),
            size: 25,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: TextFormField(
                controller: quickDocketController.invoiceNoController,
                decoration: const InputDecoration(
                  labelText: ' Invoice No ',
                  labelStyle: TextStyle(color: Colors.black),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  docketNoTextField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey, width: 1),
      ),
      padding: const EdgeInsets.only(left: 12),
      width: double.infinity,
      child: Row(
        children: [
          const HugeIcon(
            icon: HugeIcons.strokeRoundedPackage,
            color: Color(0xff232F34),
            size: 25,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: TextFormField(
                controller: quickDocketController.docketNoController,
                decoration: const InputDecoration(
                  labelText: ' Docket No ',
                  labelStyle: TextStyle(color: Colors.black),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  eWayBillTextField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey, width: 1),
      ),
      padding: const EdgeInsets.only(left: 12),
      width: double.infinity,
      child: Row(
        children: [
          const HugeIcon(
            icon: HugeIcons.strokeRoundedFile01,
            color: Color(0xff232F34),
            size: 25,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Form(
                key: eWayBillFromKey,
                child: TextFormField(
                  controller: quickDocketController.eWayBillNoController,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(12),
                  ],
                  onChanged: (value) {
                    if (value.length == 12) {
                      quickDocketController.getEWayBillDetailsApi(eWayBillNo: value);
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: ' EWay Bill No ',
                    labelStyle: TextStyle(color: Colors.black),
                    border: InputBorder.none,
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value != null && value.isNotEmpty && value.length != 12) {
                      return 'EWay Bill No must be 12 digits';
                    }
                    return null;
                  },
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () => quickDocketController.addInvoice(),
            icon: const Icon(Icons.add_circle, color: Color(0xff232F34), size: 30),
          ),
        ],
      ),
    );
  }

  eWayInvoiceValueTextField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey, width: 1),
      ),
      padding: const EdgeInsets.only(left: 12),
      width: double.infinity,
      child: Row(
        children: [
          const HugeIcon(
            icon: HugeIcons.strokeRoundedMoney02,
            color: Color(0xff232F34),
            size: 25,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Form(
                key: eWayInvoiceValueFromKey,
                child: TextFormField(
                  controller: quickDocketController.eWayInvoiceValueController,
                  decoration: const InputDecoration(
                    labelText: ' E-Way Invoice Value ',
                    labelStyle: TextStyle(color: Colors.black),
                    border: InputBorder.none,
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter E-Way Invoice Value';
                    }
                    return null;
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  approxWeightTextField() {
    return Form(
      key: approxWeightFromKey,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: Colors.grey, width: 1),
        ),
        padding: const EdgeInsets.only(left: 8),
        width: double.infinity,
        child: Row(
          children: [
            const HugeIcon(
              icon: HugeIcons.strokeRoundedListView,
              color: Color(0xff232F34),
              size: 20,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: TextFormField(
                  focusNode: quickDocketController.approxWeightFocusNode,
                  controller: quickDocketController.approxWeightController,
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      num weight = num.parse(value);
                      if (weight < 0) {
                        quickDocketController.approxWeightController.text = '0.0';
                      }
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'Approx Weight',
                    labelStyle: TextStyle(color: Colors.black),
                    border: InputBorder.none,
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter Approx Weight';
                    }
                    return null;
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InfoText() {
    return Row(
      children: [
        const HugeIcon(
          icon: HugeIcons.strokeRoundedInformationCircle,
          color: Color(0xff232F34),
          size: 20,
        ),
        Padding(
          padding: const EdgeInsets.only(left: 10),
          child: TmsText(
            textAlign: TextAlign.start,
            text:
                'Please enter correct docket no. \nIf you don’t have docket no. system will auto generate it.',
            fontSize: 10,
            color: Color(0xff232F34),
          ),
        ),
      ],
    );
  }

  customInfo({required String text}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          const HugeIcon(
            icon: HugeIcons.strokeRoundedInformationCircle,
            color: Color(0xff232F34),
            size: 20,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: TmsText(
              textAlign: TextAlign.start,
              text: text,
              fontSize: 10,
              color: Color(0xff232F34),
            ),
          ),
        ],
      ),
    );
  }

  consignorDropdown(context) {
    return Obx(
      () => Dropdown(
        icon: const HugeIcon(
          icon: HugeIcons.strokeRoundedPackage,
          color: Color(0xff232F34),
          size: 28,
        ),
        height: 28.0.obs,
        enabled: (quickDocketController.customerList.isNotEmpty ? true : false).obs,
        isSize: false,
        text: quickDocketController.consignorNameRx.value.isEmpty 
            ? 'Select Consignor '.obs 
            : '  ${quickDocketController.consignorNameRx.value}'.obs,
        selectedItem: quickDocketController.consignorNameRx.value.isEmpty 
            ? null 
            : quickDocketController.consignorNameRx,
        list: quickDocketController.customerList.map((element) => '${element.custcd} - ${element.custnm}').toList(),
        onChanged: (value) {
          quickDocketController.consignorSelectName(value ?? '');
        },
        globalKey: consignorFromKey,
        validator: (value) {
          if (value == null || value == '') {
            return 'Please Select Consignor ';
          }
          return null;
        },
      ),
    );
  }

  consigneeDropdown(context) {
    return Obx(
      () => Dropdown(
        icon: const HugeIcon(
          icon: HugeIcons.strokeRoundedPackage,
          color: Color(0xff232F34),
          size: 28,
        ),
        height: 28.0.obs,
        enabled: (quickDocketController.consignorConsigneeList.isNotEmpty ? true : false).obs,
        isSize: false,
        text: quickDocketController.consigneeNameRx.value.isEmpty 
            ? 'Select Consignee '.obs 
            : '  ${quickDocketController.consigneeNameRx.value}'.obs,
        selectedItem: quickDocketController.consigneeNameRx.value.isEmpty 
            ? null 
            : quickDocketController.consigneeNameRx,
        list: quickDocketController.consignorConsigneeList.map((element) => element.custnm).toList(),
        onChanged: (value) {
          quickDocketController.consigneeSelectName(value ?? '');
        },
        globalKey: consigneeFromKey,
        validator: (value) {
          if (value == null || value == '') {
            return 'Please Select Consignee ';
          }
          return null;
        },
      ),
    );
  }
}
