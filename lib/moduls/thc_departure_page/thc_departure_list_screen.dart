import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import '../../widgets/tms_normaltext.dart';
import 'thc_departure_controller.dart';

class THCDepartureListScreen extends GetView<THCDepartureController> {
  const THCDepartureListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF5F8),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range, color: Colors.white, size: 26),
            tooltip: 'Filter by Date',
            onPressed: () => _showDateFilterDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white, size: 26),
            tooltip: 'Refresh List',
            onPressed: () => controller.fetchTHCForDeparture(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Date Range Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'FROM',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Obx(() => Text(
                                    controller.fromDateStr.value,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  )),
                            ],
                          ),
                        ),
                        Container(
                          height: 26,
                          width: 1,
                          color: const Color(0xFFE0E0E0),
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'TO',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Obx(() => Text(
                                    controller.toDateStr.value,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  )),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => _showDateFilterDialog(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xff232F34),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Change',
                        style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE0E0E0)),

            // Content Area
            Expanded(
              child: Obx(() {
                if (controller.isLoadingList.value) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xff232F34)),
                  );
                }

                if (controller.filteredThcDepartureList.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const HugeIcon(
                          icon: HugeIcons.strokeRoundedDeliverySent02,
                          color: Colors.grey,
                          size: 60,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No THC found for Departure',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black54),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff232F34),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () => controller.fetchTHCForDeparture(),
                          icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
                          label: const Text('Refresh', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: const Color(0xff232F34),
                  onRefresh: () => controller.fetchTHCForDeparture(showLoading: false),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: controller.filteredThcDepartureList.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = controller.filteredThcDepartureList[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.withOpacity(0.3)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              offset: const Offset(0, 3),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              if (item.thcno != null && item.thcno!.isNotEmpty) {
                                controller.fetchTHCDetailsAndOpenSubmit(item.thcno!);
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: const Color(0xff232F34).withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const HugeIcon(
                                          icon: HugeIcons.strokeRoundedDeliveryTruck01,
                                          color: Color(0xff232F34),
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.thcno ?? 'N/A',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                                color: Color(0xff232F34),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Row(
                                              children: [
                                                const Text(
                                                  'Branch: ',
                                                  style: TextStyle(fontSize: 13, color: Colors.black54),
                                                ),
                                                Text(
                                                  item.thcbr ?? 'N/A',
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Colors.grey),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  const Divider(height: 1),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          const HugeIcon(
                                            icon: HugeIcons.strokeRoundedCalendar03,
                                            color: Colors.black54,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            item.thCDate ?? '',
                                            style: const TextStyle(fontSize: 13, color: Colors.black87),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE8F5E9),
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: const Color(0xFF81C784)),
                                        ),
                                        child: const Text(
                                          'Ready for Departure',
                                          style: TextStyle(
                                            color: Color(0xFF2E7D32),
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  void _showDateFilterDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Filter by Date Range',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xff232F34)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: controller.fromDateController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'From Date',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today, color: Color(0xff232F34)),
                ),
                onTap: () async {
                  DateTime initial = DateTime.now().subtract(const Duration(days: 7));
                  for (String format in ['dd MMM yyyy', 'dd MMMM yyyy', 'yyyy-MM-dd']) {
                    try {
                      initial = DateFormat(format).parse(controller.fromDateController.text);
                      break;
                    } catch (_) {}
                  }
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: initial,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2035),
                  );
                  if (picked != null) {
                    controller.fromDateController.text = DateFormat('dd MMM yyyy').format(picked);
                    controller.fromDateStr.value = controller.fromDateController.text;
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: controller.toDateController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'To Date',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today, color: Color(0xff232F34)),
                ),
                onTap: () async {
                  DateTime initial = DateTime.now();
                  for (String format in ['dd MMM yyyy', 'dd MMMM yyyy', 'yyyy-MM-dd']) {
                    try {
                      initial = DateFormat(format).parse(controller.toDateController.text);
                      break;
                    } catch (_) {}
                  }
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: initial,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2035),
                  );
                  if (picked != null) {
                    controller.toDateController.text = DateFormat('dd MMM yyyy').format(picked);
                    controller.toDateStr.value = controller.toDateController.text;
                  }
                },
              ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff232F34),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  Get.back();
                  controller.fetchTHCForDeparture();
                },
                child: const Text('Apply Filter', style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
}
