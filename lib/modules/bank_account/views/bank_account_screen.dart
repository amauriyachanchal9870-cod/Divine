import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../Routes/my_routes.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../../../Utilities/custom_appbar.dart';
import '../../../Utilities/helper.dart';
import '../../withdrawal/widgets/withdrawal_info_card.dart';
import '../controllers/bank_account_controller.dart';
import '../models/bank_account_model.dart';
import '../widgets/add_bank_account_card.dart';
import '../widgets/bank_account_card.dart';

class BankAccountScreen extends StatefulWidget {
  const BankAccountScreen({super.key});

  @override
  State<BankAccountScreen> createState() => _BankAccountScreenState();
}

class _BankAccountScreenState extends State<BankAccountScreen> {
  late final BankAccountController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<BankAccountController>()
        ? Get.find<BankAccountController>()
        : Get.put(BankAccountController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadBankAccounts();
    });
  }

  Future<void> _confirmDeleteAccount(BankAccountModel account) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppTheme.whiteColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete Bank Account',
          style: AppFonts.titleStyle.copyWith(
            fontSize: 17,
            color: AppTheme.secondaryColor,
          ),
        ),
        content: Text(
          'Are you sure you want to remove ${account.bankNameWithMasked}?',
          style: AppFonts.regularText.copyWith(
            fontSize: 13.5,
            color: AppTheme.subTextColor,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              'Cancel',
              style: AppFonts.mediumText.copyWith(color: AppTheme.subTextColor),
            ),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.redTextColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Delete',
              style: AppFonts.semiBoldText.copyWith(
                fontSize: 13,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final ok = await controller.deleteBankAccount(account.id);
      if (ok) {
        final msg = controller.lastActionMessage.value.trim();
        showSnackBar(msg.isNotEmpty ? msg : 'Bank account removed.', true);
      } else {
        final err = controller.errorMessage.value.trim();
        showSnackBar(err.isNotEmpty ? err : 'Unable to delete bank account.', false);
      }
    }
  }

  Future<void> _handleSelectAccount(BankAccountModel account) async {
    if (!account.isVerified) {
      showSnackBar(
        'Only verified bank accounts can be selected for withdrawals.',
        false,
      );
      return;
    }
    if (account.isSelected) return;
    final ok = await controller.selectBankAccount(account);
    if (ok) {
      final msg = controller.lastActionMessage.value.trim();
      showSnackBar(
        msg.isNotEmpty ? msg : '${account.bankName} selected for withdrawals.',
        true,
      );
    } else if (controller.errorMessage.value.trim().isNotEmpty) {
      showSnackBar(controller.errorMessage.value.trim(), false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.whiteColor,
      appBar: CustomAppBar(
        titleText: 'Bank Account',
        backgroundColor: AppTheme.whiteColor,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.bankAccounts.isEmpty) {
          return Center(
            child: CircularProgressIndicator(
              color: AppTheme.primaryDeepBlue,
            ),
          );
        }

        final accounts = controller.bankAccounts;
        final infoNote = controller.infoNote.value.trim();

        if (controller.errorMessage.value.isNotEmpty && accounts.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 40,
                    color: AppTheme.hintTextColor,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: AppFonts.mediumText.copyWith(
                      color: AppTheme.subTextColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: controller.loadBankAccounts,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryDeepBlue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.loadBankAccounts,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (accounts.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.greyBg50,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.fieldBorderColor),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.account_balance_outlined,
                          size: 36,
                          color: AppTheme.hintTextColor,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No bank accounts added yet.',
                          style: AppFonts.mediumText.copyWith(
                            fontSize: 13.5,
                            color: AppTheme.subTextColor,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: accounts.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      final account = accounts[index];
                      return BankAccountCard(
                        account: account,
                        showAccountType: true,
                        showActionMenu: true,
                        highlightSelected: accounts.length > 1 || account.isSelected,
                        onTap: () => _handleSelectAccount(account),
                        onSelect: () => _handleSelectAccount(account),
                        onEdit: () => Get.toNamed(
                          MyRouters.addBankAccountScreen,
                          arguments: account,
                        ),
                        onDelete: () => _confirmDeleteAccount(account),
                      );
                    },
                  ),
                const SizedBox(height: 16),
                AddBankAccountCard(
                  onTap: () => Get.toNamed(MyRouters.addBankAccountScreen),
                ),
                if (infoNote.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  WithdrawalInfoCard(message: infoNote),
                ],
              ],
            ),
          ),
        );
      }),
    );
  }
}
