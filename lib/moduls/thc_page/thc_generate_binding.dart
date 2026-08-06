import 'package:get/get.dart';
import 'thc_generate_controller.dart';

class THCGenerateBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<THCGenerateController>(() => THCGenerateController());
  }
}
