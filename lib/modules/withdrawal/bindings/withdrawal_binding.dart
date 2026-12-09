import 'package:get/get.dart';
import '../../bank_account/controllers/bank_account_controller.dart';
import '../controllers/withdrawal_controller.dart';

class WithdrawalBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<BankAccountController>()) {
      Get.put<BankAccountController>(BankAccountController());
    }
    if (!Get.isRegistered<WithdrawalController>()) {
      Get.put<WithdrawalController>(WithdrawalController());
    }
  }
}
