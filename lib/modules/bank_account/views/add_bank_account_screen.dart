import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../Utilities/app_fonts.dart';
import '../../../Utilities/app_theme.dart';
import '../../../Utilities/custom_appbar.dart';
import '../../../Utilities/custom_textfield.dart';
import '../../../Utilities/helper.dart';
import '../../withdrawal/widgets/withdrawal_primary_button.dart';
import '../controllers/bank_account_controller.dart';
import '../models/bank_account_model.dart';

class AddBankAccountScreen extends StatefulWidget {
  const AddBankAccountScreen({super.key});

  @override
  State<AddBankAccountScreen> createState() => _AddBankAccountScreenState();
}

class _AddBankAccountScreenState extends State<AddBankAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  late final BankAccountController controller;

  late final TextEditingController _holderNameController;
  late final TextEditingController _bankNameController;
  late final TextEditingController _accountNumberController;
  late final TextEditingController _confirmAccountNumberController;
  late final TextEditingController _ifscController;

  late BankAccountType _selectedAccountType;
  BankAccountModel? _editingAccount;

  final TextInputFormatter _upperCaseFormatter = TextInputFormatter.withFunction(
    (oldValue, newValue) => TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    ),
  );

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<BankAccountController>()
        ? Get.find<BankAccountController>()
        : Get.put(BankAccountController());

    final arg = Get.arguments;
    _editingAccount = arg is BankAccountModel ? arg : null;

    _holderNameController = TextEditingController(
      text: _editingAccount?.accountHolderName ?? '',
    );
    _bankNameController = TextEditingController(
      text: _editingAccount?.bankName ?? '',
    );
    _accountNumberController = TextEditingController(
      text: _editingAccount?.accountNumber ?? '',
    );
    _confirmAccountNumberController = TextEditingController(
      text: _editingAccount?.accountNumber ?? '',
    );
    _ifscController = TextEditingController(
      text: _editingAccount?.ifscCode ?? '',
    );
    _selectedAccountType =
        _editingAccount?.accountType ?? BankAccountType.current;
  }

  @override
  void dispose() {
    _holderNameController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _confirmAccountNumberController.dispose();
    _ifscController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final bool success;
    if (_editingAccount != null) {
      success = await controller.updateBankAccount(
        existing: _editingAccount!,
        accountHolderName: _holderNameController.text,
        bankName: _bankNameController.text,
        accountNumber: _accountNumberController.text,
        ifscCode: _ifscController.text,
        accountType: _selectedAccountType,
      );
    } else {
      success = await controller.addBankAccount(
        accountHolderName: _holderNameController.text,
        bankName: _bankNameController.text,
        accountNumber: _accountNumberController.text,
        ifscCode: _ifscController.text,
        accountType: _selectedAccountType,
      );
    }

    if (success) {
      final serverMessage = controller.lastActionMessage.value.trim();
      Get.back();
      showSnackBar(
        serverMessage.isNotEmpty
            ? serverMessage
            : (_editingAccount != null
                ? 'Bank account updated successfully.'
                : 'Bank account added and sent for Admin verification.'),
        true,
      );
    } else if (controller.errorMessage.value.isNotEmpty) {
      showSnackBar(controller.errorMessage.value, false);
    }
  }

  Widget _buildLabel(String text) {
    return Row(
      children: [
        Text(
          text,
          style: AppFonts.semiBoldText.copyWith(
            fontSize: 13.5,
            color: AppTheme.secondaryColor,
          ),
        ),
        Text(
          ' *',
          style: AppFonts.semiBoldText.copyWith(
            fontSize: 13.5,
            color: AppTheme.redTextColor,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _editingAccount != null;

    return Scaffold(
      backgroundColor: AppTheme.whiteColor,
      appBar: CustomAppBar(
        titleText: isEdit ? 'Edit Bank Account' : 'Add New Bank Account',
        backgroundColor: AppTheme.whiteColor,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Account Holder Name'),
                    const SizedBox(height: 8),
                    CommonTextField(
                      controller: _holderNameController,
                      hintText: 'Enter account holder name',
                      borderColor: AppTheme.fieldBorderColor,
                      borderRadius: 10,
                      inputFormatters: [NoSpaceAtStartFormatter()],
                      validator: controller.validateAccountHolderName,
                    ),
                    const SizedBox(height: 16),

                    _buildLabel('Bank Name'),
                    const SizedBox(height: 8),
                    CommonTextField(
                      controller: _bankNameController,
                      hintText: 'e.g. HDFC Bank',
                      borderColor: AppTheme.fieldBorderColor,
                      borderRadius: 10,
                      inputFormatters: [NoSpaceAtStartFormatter()],
                      validator: controller.validateBankName,
                    ),
                    const SizedBox(height: 16),

                    _buildLabel('Account Number'),
                    const SizedBox(height: 8),
                    CommonTextField(
                      controller: _accountNumberController,
                      hintText: 'Enter account number',
                      keyboardType: TextInputType.number,
                      borderColor: AppTheme.fieldBorderColor,
                      borderRadius: 10,
                      maxLength: 18,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: (val) => controller.validateAccountNumber(
                        val,
                        allowEmpty: isEdit &&
                            !(_editingAccount?.hasFullAccountNumber ?? false) &&
                            _confirmAccountNumberController.text.trim().isEmpty,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildLabel('Confirm Account Number'),
                    const SizedBox(height: 8),
                    CommonTextField(
                      controller: _confirmAccountNumberController,
                      hintText: 'Re-enter account number',
                      keyboardType: TextInputType.number,
                      borderColor: AppTheme.fieldBorderColor,
                      borderRadius: 10,
                      maxLength: 18,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: (val) =>
                          controller.validateConfirmAccountNumber(
                        val,
                        _accountNumberController.text,
                        allowEmptyWhenAccountEmpty: isEdit &&
                            !(_editingAccount?.hasFullAccountNumber ?? false),
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildLabel('IFSC Code'),
                    const SizedBox(height: 8),
                    CommonTextField(
                      controller: _ifscController,
                      hintText: 'e.g. HDFC0001234',
                      borderColor: AppTheme.fieldBorderColor,
                      borderRadius: 10,
                      maxLength: 11,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[a-zA-Z0-9]'),
                        ),
                        _upperCaseFormatter,
                      ],
                      validator: controller.validateIfscCode,
                    ),
                    const SizedBox(height: 16),

                    _buildLabel('Account Type'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<BankAccountType>(
                      initialValue: _selectedAccountType,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppTheme.whiteColor,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: AppTheme.fieldBorderColor,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: AppTheme.fieldBorderColor,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: AppTheme.primaryDeepBlue,
                          ),
                        ),
                      ),
                      style: AppFonts.mediumText.copyWith(
                        fontSize: 14,
                        color: AppTheme.secondaryColor,
                      ),
                      items: BankAccountType.values.map((type) {
                        return DropdownMenuItem<BankAccountType>(
                          value: type,
                          child: Text(type.label),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedAccountType = val;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          Obx(
            () => WithdrawalPrimaryButton(
              label: isEdit ? 'Update Bank Account' : 'Save Bank Account',
              isLoading: controller.isSaving.value,
              onPressed: _handleSave,
            ),
          ),
        ],
      ),
    );
  }
}
