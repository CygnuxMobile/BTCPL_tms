import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../widgets/tms_button.dart';
import '../../widgets/tms_normaltext.dart';
import 'thc_departure_controller.dart';

class THCDepartureSubmitScreen extends GetView<THCDepartureController> {
  const THCDepartureSubmitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        backgroundColor: const Color(0xff232F34),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const TmsText(
          text: 'THC Departure',
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // THC Details Card
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.withValues(alpha: 0.25)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Header inside card
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: const BoxDecoration(
                          color: Color(0xff232F34),
                          borderRadius: BorderRadius.vertical(top: Radius.circular(13)),
                        ),
                        child: Row(
                          children: [
                            const HugeIcon(
                              icon: HugeIcons.strokeRoundedDeliveryTruck01,
                              color: Colors.white,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                controller.thcNoController.text.isNotEmpty
                                    ? controller.thcNoController.text
                                    : 'THC Details',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Info Rows inside Card
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _buildInfoRow(
                              icon: HugeIcons.strokeRoundedCalendar03,
                              label: 'THC Date',
                              value: controller.thcDateController.text,
                            ),
                            const Divider(height: 18),
                            _buildInfoRow(
                              icon: HugeIcons.strokeRoundedDeliveryTruck02,
                              label: 'Vehicle No.',
                              value: controller.vehNoController.text,
                            ),
                            const Divider(height: 18),
                            _buildInfoRow(
                              icon: HugeIcons.strokeRoundedRoute01,
                              label: 'Route',
                              value: controller.routeController.text,
                            ),
                            const Divider(height: 18),
                            _buildInfoRow(
                              icon: HugeIcons.strokeRoundedClock01,
                              label: 'ATA',
                              value: controller.ataController.text,
                            ),
                            const Divider(height: 18),
                            _buildInfoRow(
                              icon: HugeIcons.strokeRoundedClock01,
                              label: 'ETD',
                              value: controller.etdController.text,
                            ),
                            const Divider(height: 18),
                            _buildInfoRow(
                              icon: HugeIcons.strokeRoundedUser,
                              label: 'Emp. Code',
                              value: controller.empCodeController.text,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Departure Entry Section
                const Text(
                  'Departure Details',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff232F34),
                  ),
                ),
                const SizedBox(height: 12),

                // Out VFS (%)
                _buildFormField(
                  label: "Out VFS (%)",
                  controller: controller.outVfsController,
                  icon: HugeIcons.strokeRoundedFile01,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 14),

                // Seal No. (Read-Only)
                _buildFormField(
                  label: "Seal No.",
                  controller: controller.sealNoController,
                  icon: HugeIcons.strokeRoundedLock,
                  readOnly: true,
                ),
                const SizedBox(height: 14),

                // ATD Date & Time
                Row(
                  children: [
                    // Date
                    Expanded(
                      flex: 3,
                      child: InkWell(
                        onTap: () => controller.pickAtdDate(context),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.withValues(alpha: 0.5)),
                            color: Colors.white,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'ATD Date',
                                style: TextStyle(color: Colors.black54, fontSize: 12, fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Obx(
                                      () => Text(
                                        controller.atdDateStr.value,
                                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                  const Icon(Icons.calendar_today_rounded, size: 18, color: Color(0xff232F34)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Time
                    Expanded(
                      flex: 2,
                      child: InkWell(
                        onTap: () => controller.pickAtdTime(context),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.withValues(alpha: 0.5)),
                            color: Colors.white,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'ATD Time',
                                style: TextStyle(color: Colors.black54, fontSize: 12, fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Obx(
                                      () => Text(
                                        controller.atdTimeStr.value,
                                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                  const Icon(Icons.access_time_rounded, size: 18, color: Color(0xff232F34)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Outgoing Remarks
                _buildFormField(
                  label: "Outgoing Remarks",
                  controller: controller.outgoingRemarksController,
                  icon: HugeIcons.strokeRoundedComment01,
                  maxLines: 3,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter Outgoing Remarks';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 28),

                // Submit Button
                Obx(
                  () => TmsButton(
                    text: "SUBMIT DEPARTURE",
                    size: const Size(double.infinity, 54),
                    textSize: 16,
                    color: const Color(0xff232F34),
                    isLoading: controller.isLoadingSubmit.value,
                    onPressed: () => controller.submitTHCDeparture(),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Info row builder with consistent icon, label and bold value
  Widget _buildInfoRow({
    required List<List<dynamic>> icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HugeIcon(icon: icon, color: const Color(0xff232F34), size: 20),
        const SizedBox(width: 12),
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: Colors.black54, fontWeight: FontWeight.w600),
          ),
        ),
        const Text(
          ': ',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black54),
        ),
        Expanded(
          child: Text(
            value.isNotEmpty ? value : '-',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  /// Modern form text field builder matching app design
  Widget _buildFormField({
    required String label,
    required TextEditingController controller,
    required List<List<dynamic>> icon,
    int maxLines = 1,
    bool readOnly = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.withValues(alpha: readOnly ? 0.3 : 0.5)),
        color: readOnly ? const Color(0xFFF1F3F5) : Colors.white,
      ),
      padding: const EdgeInsets.only(left: 12),
      child: Row(
        crossAxisAlignment: maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: maxLines > 1 ? 14 : 0),
            child: HugeIcon(icon: icon, color: const Color(0xff232F34), size: 22),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextFormField(
                controller: controller,
                readOnly: readOnly,
                maxLines: maxLines,
                keyboardType: keyboardType,
                validator: validator,
                style: TextStyle(
                  color: readOnly ? Colors.black87 : Colors.black,
                  fontWeight: readOnly ? FontWeight.bold : FontWeight.normal,
                ),
                decoration: InputDecoration(
                  labelText: label,
                  labelStyle: const TextStyle(color: Colors.black54, fontSize: 14),
                  border: InputBorder.none,
                  counterText: "",
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
