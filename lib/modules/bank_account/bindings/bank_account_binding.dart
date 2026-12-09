import 'package:get/get.dart';
import '../controllers/bank_account_controller.dart';

class BankAccountBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<BankAccountController>()) {
      Get.put<BankAccountController>(BankAccountController());
    }
  }
}
