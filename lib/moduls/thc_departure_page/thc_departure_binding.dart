import 'package:get/get.dart';
import 'thc_departure_controller.dart';

class THCDepartureBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<THCDepartureController>(() => THCDepartureController());
  }
}
