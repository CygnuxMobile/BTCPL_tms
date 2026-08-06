import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import '../../widgets/app_size.dart';
import '../../widgets/custom_dropdown_search.dart';
import '../../widgets/tms_button.dart';
import '../../widgets/tms_normaltext.dart';
import 'thc_generate_controller.dart';

class THCGenerateScreen extends GetView<THCGenerateController> {
  const THCGenerateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xff232F34),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const TmsText(
          text: 'THC Generate',
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Basic Details'),
              const SizedBox(height: 10),
              
              // THC Date
              _buildLabel('THC Date', isRequired: true),
              const SizedBox(height: 5),
              TextFormField(
                controller: controller.thcDateController,
                readOnly: true,
                decoration: _buildInputDecoration('THC Date', Icons.calendar_today),
                validator: (value) => (value == null || value.isEmpty) ? 'Date is required' : null,
                onTap: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2101),
                  );
                  if (pickedDate != null) {
                    controller.thcDateController.text = 
                        DateFormat('dd MMMM yyyy').format(pickedDate);
                  }
                },
              ),
              const SizedBox(height: 15),

              // Route Name
              _buildLabel('Route Name', isRequired: true),
              const SizedBox(height: 5),
              Obx(() => Dropdown(
                text: 'Select Route'.obs,
                list: controller.routeList.map((e) => e.myRouteName).toList(),
                selectedItem: controller.selectedRouteName,
                validator: (value) => (value == null || value.isEmpty) ? 'Route is required' : null,
                onChanged: (value) {
                  if (value != null) {
                    var route = controller.routeList.firstWhere((e) => e.myRouteName == value);
                    controller.selectedRoute.value = route;
                    controller.selectedRouteName.value = value;
                    controller.fetchAvailableManifests(value);
                  }
                },
                isSize: false,
                enabled: true.obs,
                icon: const Icon(Icons.route, color: Color(0xff232F34)),
              )),
              const SizedBox(height: 20),

              _buildSectionTitle('Vendor & Vehicle'),
              const SizedBox(height: 10),

              // Vendor Type
              _buildLabel('Vendor Type', isRequired: true),
              const SizedBox(height: 5),
              Obx(() => Dropdown(
                text: 'Select Vendor Type'.obs,
                list: controller.vendorTypeList.map((e) => e.vendorType).toList(),
                validator: (value) => (value == null || value.isEmpty) ? 'Vendor Type is required' : null,
                onChanged: (value) {
                  var selected = controller.vendorTypeList.firstWhere((e) => e.vendorType == value);
                  controller.selectedVendorType.value = selected;
                  controller.resetVendorAndVehicle();
                  controller.fetchVendors(selected.vendorType_Code);
                },
                isSize: false,
                enabled: true.obs,
                icon: const Icon(Icons.category, color: Color(0xff232F34)),
              )),
              const SizedBox(height: 15),

              // Vendor Name
              Obx(() {
                bool isMarket = controller.selectedVendorType.value?.vendorType_Code == "XX";
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel(isMarket ? 'Market Vendor Name' : 'Vendor Name', isRequired: true),
                    const SizedBox(height: 5),
                    Dropdown(
                      text: (isMarket ? 'Select Market Vendor' : 'Select Vendor').obs,
                      list: controller.vendorList.map((e) => e.vendor_Name).toList(),
                      selectedItem: controller.selectedVendorName,
                      validator: (value) => (value == null || value.isEmpty) ? 'Vendor is required' : null,
                      onChanged: (value) {
                        if (value != null && value.isNotEmpty) {
                          var selected = controller.vendorList.firstWhere((e) => e.vendor_Name == value);
                          controller.selectedVendor.value = selected;
                          controller.selectedVendorName.value = value;
                          controller.vehicleList.clear();
                          controller.selectedVehicle.value = null;
                          controller.selectedVehicleNo.value = "";
                          controller.fetchVehicles(selected.vendor_Code, controller.selectedVendorType.value!.vendorType_Code);
                        }
                      },
                      isSize: false,
                      enabled: (controller.vendorList.isNotEmpty).obs,
                      icon: const Icon(Icons.person, color: Color(0xff232F34)),
                    ),
                    const SizedBox(height: 15),
                  ],
                );
              }),

              // Vehicle No
              Obx(() {
                if (controller.selectedVendorType.value?.vendorType_Code == "XX") {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Manual Vehicle No', isRequired: true),
                      const SizedBox(height: 5),
                      TextFormField(
                        controller: controller.manualVehicleNoController,
                        decoration: _buildInputDecoration('Enter Vehicle No', Icons.local_shipping),
                        validator: (value) => (value == null || value.isEmpty) ? 'Vehicle No is required' : null,
                      ),
                      const SizedBox(height: 15),
                    ],
                  );
                } else {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Vehicle No', isRequired: true),
                      const SizedBox(height: 5),
                      Dropdown(
                        text: 'Select Vehicle'.obs,
                        list: controller.vehicleList.map((e) => e.vehno).toList(),
                        selectedItem: controller.selectedVehicleNo,
                        validator: (value) => (value == null || value.isEmpty) ? 'Vehicle is required' : null,
                        onChanged: (value) {
                          if (value != null) {
                            var selected = controller.vehicleList.firstWhere((e) => e.vehno == value);
                            controller.selectedVehicle.value = selected;
                            controller.selectedVehicleNo.value = value;
                            controller.fetchVehicleDetails(selected.vehno);
                          }
                        },
                        isSize: false,
                        enabled: (controller.vehicleList.isNotEmpty).obs,
                        icon: const Icon(Icons.local_shipping, color: Color(0xff232F34)),
                      ),
                      const SizedBox(height: 15),
                      Obx(() {
                        bool isOwn = controller.selectedVendorType.value?.vendorType.toUpperCase() == "OWN";
                        bool hasTripsheet = controller.tripsheetNo.value.isNotEmpty;

                        if (!isOwn && !hasTripsheet) return const SizedBox();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('Tripsheet No', isRequired: isOwn),
                            const SizedBox(height: 5),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                              decoration: BoxDecoration(
                                color: hasTripsheet ? Colors.grey[200] : Colors.red.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: hasTripsheet ? Colors.grey.withOpacity(0.5) : Colors.red.withOpacity(0.5),
                                ),
                              ),
                              child: TmsText(
                                text: hasTripsheet ? controller.tripsheetNo.value : "No Tripsheet Found",
                                fontWeight: FontWeight.bold,
                                color: hasTripsheet ? Colors.black : Colors.red,
                              ),
                            ),
                            const SizedBox(height: 15),
                          ],
                        );
                      }),
                    ],
                  );
                }
              }),

              const SizedBox(height: 5),
              _buildSectionTitle('Driver & Supervisor'),
              const SizedBox(height: 10),

              // Driver Name
              _buildLabel('Driver Name', isRequired: true),
              const SizedBox(height: 5),
              TextFormField(
                controller: controller.driverNameController,
                decoration: _buildInputDecoration('Driver Name', Icons.person_pin),
                validator: (value) => (value == null || value.isEmpty) ? 'Driver Name is required' : null,
              ),
              const SizedBox(height: 15),

              // Mobile Number
              _buildLabel('Mobile Number', isRequired: true),
              const SizedBox(height: 5),
              TextFormField(
                controller: controller.mobileNoController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: _buildInputDecoration('Mobile Number', Icons.phone).copyWith(
                  counterText: "",
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Mobile Number is required';
                  }
                  if (value.length != 10) {
                    return 'Mobile number must be 10 digits';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              // Loading Supervisor
              _buildLabel('Loading Supervisor', isRequired: true),
              const SizedBox(height: 5),
              TextFormField(
                controller: controller.loadingSupervisorController,
                decoration: _buildInputDecoration('Loading Supervisor', Icons.supervisor_account),
                validator: (value) => (value == null || value.isEmpty) ? 'Supervisor is required' : null,
              ),
              const SizedBox(height: 15),

              // Eway Bill (Autogenerate info)
              // Container(
              //   padding: const EdgeInsets.all(12),
              //   decoration: BoxDecoration(
              //     color: Colors.blue.withOpacity(0.1),
              //     borderRadius: BorderRadius.circular(10),
              //     border: Border.all(color: Colors.blue.withOpacity(0.3)),
              //   ),
              //   child: Row(
              //     children: [
              //       const Icon(Icons.info_outline, color: Colors.blue),
              //       const SizedBox(width: 10),
              //       Expanded(
              //         child: const TmsText(
              //           text: 'Eway bill will be autogenerated upon submission.',
              //           fontSize: 13,
              //           color: Colors.blue,
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
              // const SizedBox(height: 20),

              _buildSectionTitle('List of Manifests (MF)'),
              const SizedBox(height: 10),

              Obx(() => InkWell(
                    onTap: controller.availableManifests.isEmpty
                        ? null
                        : () => _showManifestSelectionSheet(context),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TmsText(
                            text: controller.selectedManifests.isEmpty
                                ? 'Select Manifests'
                                : '${controller.selectedManifests.length} Manifests Selected',
                            fontWeight: FontWeight.w600,
                            color: controller.availableManifests.isEmpty ? Colors.grey : const Color(0xff232F34),
                          ),
                          Icon(
                            Icons.arrow_drop_down_circle_outlined,
                            color: controller.availableManifests.isEmpty ? Colors.grey : const Color(0xff232F34),
                          ),
                        ],
                      ),
                    ),
                  )),

              const SizedBox(height: 10),

              Obx(() => controller.selectedManifests.isEmpty
                  ? const SizedBox()
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.selectedManifests.length,
                      itemBuilder: (context, index) {
                        final item = controller.selectedManifests[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(color: Colors.grey.withOpacity(0.2)),
                          ),
                          child: ListTile(
                            dense: true,
                            title: TmsText(text: item.tcno, fontWeight: FontWeight.bold),
                            subtitle: TmsText(
                              text: 'Date: ${item.tCDate} | Pkgs: ${item.packages} | Wt: ${item.weight}',
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.close, size: 18, color: Colors.red),
                              onPressed: () => controller.toggleManifestSelection(item),
                            ),
                          ),
                        );
                      },
                    )),

              const SizedBox(height: 30),
              Obx(() => TmsButton(
                text: 'Generate THC',
                isLoading: controller.isLoadingSubmit.value,
                onPressed: () => controller.submitTHC(),
                size: const Size(double.infinity, 50),
              )),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showManifestSelectionSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const TmsText(
                  text: 'Select Manifests',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const Divider(),
            Obx(() => CheckboxListTile(
                  title: const TmsText(text: 'Select All', fontWeight: FontWeight.bold),
                  value: controller.isAllSelected,
                  onChanged: (val) => controller.selectAllManifests(val ?? false),
                  activeColor: const Color(0xff232F34),
                  controlAffinity: ListTileControlAffinity.leading,
                )),
            const Divider(),
            Expanded(
              child: Obx(() => ListView.builder(
                    itemCount: controller.availableManifests.length,
                    itemBuilder: (context, index) {
                      final item = controller.availableManifests[index];
                      return Obx(() {
                        final isSelected = controller.selectedManifests.contains(item);
                        return CheckboxListTile(
                          value: isSelected,
                          onChanged: (val) => controller.toggleManifestSelection(item),
                          title: TmsText(text: item.tcno, fontWeight: FontWeight.bold),
                          subtitle: TmsText(
                            text: 'Date: ${item.tCDate} | Pkgs: ${item.packages} | Wt: ${item.weight}',
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                          activeColor: const Color(0xff232F34),
                        );
                      });
                    },
                  )),
            ),
            const SizedBox(height: 10),
            TmsButton(
              text: 'Done',
              onPressed: () => Get.back(),
              size: const Size(double.infinity, 45),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildSectionTitle(String title) {
    return TmsText(
      text: title,
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: const Color(0xff232F34),
    );
  }

  Widget _buildLabel(String label, {bool isRequired = false}) {
    return Row(
      children: [
        TmsText(
          text: label,
          fontSize: 14,
          color: Colors.grey[700] ?? Colors.grey,
        ),
        if (isRequired)
          const TmsText(
            text: ' *',
            color: Colors.red,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
      ],
    );
  }

  InputDecoration _buildInputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xff232F34)),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.withOpacity(0.5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.withOpacity(0.5)),
      ),
    );
  }
}
