import 'package:get/get.dart';
import '../models/bank_account_model.dart';
import '../repositories/bank_account_repository.dart';

class BankAccountController extends GetxController {
  final BankAccountRepository _repository;

  BankAccountController({BankAccountRepository? repository})
      : _repository = repository ?? ApiBankAccountRepository();

  final RxList<BankAccountModel> bankAccounts = <BankAccountModel>[].obs;
  final Rxn<BankAccountModel> selectedBankAccount = Rxn<BankAccountModel>();
  final RxString infoNote = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString lastActionMessage = ''.obs;

  static final RegExp _ifscRegex = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');

  @override
  void onInit() {
    super.onInit();
    loadBankAccounts();
  }

  Future<void> loadBankAccounts() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final response = await _repository.getBankAccountsResponse();
      bankAccounts.assignAll(response.accounts);
      infoNote.value = response.infoNote ?? '';
      _syncSelectedAccount(response.accounts, defaultAccount: response.defaultAccount);
    } on BankAccountException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to load bank accounts.';
    } finally {
      isLoading.value = false;
    }
  }

  void _syncSelectedAccount(
    List<BankAccountModel> list, {
    BankAccountModel? defaultAccount,
  }) {
    final active = list.firstWhereOrNull((a) => a.isSelected && a.isVerified) ??
        (defaultAccount != null && defaultAccount.isVerified
            ? defaultAccount
            : null) ??
        list.firstWhereOrNull((a) => a.isVerified);
    selectedBankAccount.value = active;
  }

  Future<bool> addBankAccount({
    required String accountHolderName,
    required String bankName,
    required String accountNumber,
    required String ifscCode,
    required BankAccountType accountType,
    bool setAsDefault = false,
  }) async {
    if (isSaving.value) return false;
    try {
      isSaving.value = true;
      errorMessage.value = '';
      lastActionMessage.value = '';
      final newAccount = BankAccountModel(
        id: '',
        bankName: bankName.trim(),
        accountHolderName: accountHolderName.trim(),
        accountNumber: accountNumber.replaceAll(RegExp(r'\s+'), ''),
        ifscCode: ifscCode.trim().toUpperCase(),
        accountType: accountType,
        verificationStatus: BankVerificationStatus.pending,
        isSelected: setAsDefault,
      );
      final result = await _repository.addBankAccount(newAccount);
      lastActionMessage.value = result.message ?? '';
      final refreshed = await _repository.getBankAccountsResponse();
      bankAccounts.assignAll(refreshed.accounts);
      infoNote.value = refreshed.infoNote ?? infoNote.value;
      _syncSelectedAccount(refreshed.accounts, defaultAccount: refreshed.defaultAccount);
      return true;
    } on BankAccountException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Failed to add bank account.';
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> updateBankAccount({
    required BankAccountModel existing,
    required String accountHolderName,
    required String bankName,
    required String accountNumber,
    required String ifscCode,
    required BankAccountType accountType,
  }) async {
    if (isSaving.value) return false;
    try {
      isSaving.value = true;
      errorMessage.value = '';
      lastActionMessage.value = '';
      final normalizedAccountNumber =
          accountNumber.replaceAll(RegExp(r'\s+'), '');
      final updatedModel = existing.copyWith(
        bankName: bankName.trim(),
        accountHolderName: accountHolderName.trim(),
        accountNumber: normalizedAccountNumber.isNotEmpty
            ? normalizedAccountNumber
            : existing.accountNumber,
        ifscCode: ifscCode.trim().toUpperCase(),
        accountType: accountType,
      );
      final result = await _repository.updateBankAccount(updatedModel);
      lastActionMessage.value = result.message ?? '';
      final refreshed = await _repository.getBankAccountsResponse();
      bankAccounts.assignAll(refreshed.accounts);
      infoNote.value = refreshed.infoNote ?? infoNote.value;
      _syncSelectedAccount(refreshed.accounts, defaultAccount: refreshed.defaultAccount);
      return true;
    } on BankAccountException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Failed to update bank account.';
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> deleteBankAccount(String accountId) async {
    try {
      errorMessage.value = '';
      lastActionMessage.value = '';
      final msg = await _repository.deleteBankAccount(accountId);
      lastActionMessage.value = msg ?? '';
      final refreshed = await _repository.getBankAccountsResponse();
      bankAccounts.assignAll(refreshed.accounts);
      infoNote.value = refreshed.infoNote ?? infoNote.value;
      _syncSelectedAccount(refreshed.accounts, defaultAccount: refreshed.defaultAccount);
      return true;
    } on BankAccountException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Failed to delete bank account.';
      return false;
    }
  }

  Future<bool> selectBankAccount(BankAccountModel account) async {
    if (!account.isVerified) {
      errorMessage.value =
          'Only verified bank accounts can be selected for withdrawals.';
      return false;
    }
    try {
      errorMessage.value = '';
      lastActionMessage.value = '';
      final result = await _repository.selectBankAccount(account.id);
      lastActionMessage.value = result.message ?? '';
      final refreshed = await _repository.getBankAccountsResponse();
      bankAccounts.assignAll(refreshed.accounts);
      infoNote.value = refreshed.infoNote ?? infoNote.value;
      _syncSelectedAccount(refreshed.accounts, defaultAccount: refreshed.defaultAccount);
      return true;
    } on BankAccountException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Failed to select bank account.';
      return false;
    }
  }

  String? validateAccountHolderName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Account holder name is required';
    }
    if (trimmed.length < 3) {
      return 'Enter valid account holder name';
    }
    return null;
  }

  String? validateBankName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Bank name is required';
    }
    if (trimmed.length < 2) {
      return 'Enter valid bank name';
    }
    return null;
  }

  String? validateAccountNumber(
    String? value, {
    bool allowEmpty = false,
  }) {
    final digits = (value ?? '').replaceAll(RegExp(r'\s+'), '');
    if (digits.isEmpty) {
      return allowEmpty ? null : 'Account number is required';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(digits)) {
      return 'Account number must contain only digits';
    }
    if (digits.length < 9 || digits.length > 18) {
      return 'Enter a valid account number (9-18 digits)';
    }
    return null;
  }

  String? validateConfirmAccountNumber(
    String? value,
    String accountNumber, {
    bool allowEmptyWhenAccountEmpty = false,
  }) {
    final confirmDigits = (value ?? '').replaceAll(RegExp(r'\s+'), '');
    final originalDigits = accountNumber.replaceAll(RegExp(r'\s+'), '');
    if (allowEmptyWhenAccountEmpty &&
        originalDigits.isEmpty &&
        confirmDigits.isEmpty) {
      return null;
    }
    if (confirmDigits.isEmpty) {
      return 'Please confirm your account number';
    }
    if (confirmDigits != originalDigits) {
      return 'Account numbers do not match';
    }
    return null;
  }

  String? validateIfscCode(String? value) {
    final normalized = (value ?? '').trim().toUpperCase();
    if (normalized.isEmpty) {
      return 'IFSC code is required';
    }
    if (!_ifscRegex.hasMatch(normalized)) {
      return 'Enter valid 11-character IFSC (e.g. HDFC0001234)';
    }
    return null;
  }
}
