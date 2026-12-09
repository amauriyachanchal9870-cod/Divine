import '../../bank_account/models/bank_account_model.dart';
import 'withdrawal_request_model.dart';

class WithdrawalSubmissionResult {
  final WithdrawalRequestModel request;
  final String? message;

  const WithdrawalSubmissionResult({
    required this.request,
    this.message,
  });
}

class CampaignWithdrawalPreviewModel {
  final String withdrawalType;
  final String campaignId;
  final String? campaignCode;
  final String? campaignTitle;
  final String? campaignDescription;
  final bool isVerified;
  final bool isWithdrawalEligible;
  final String? eligibilityReason;
  final double collectedAmount;
  final String? collectedFormatted;
  final double platformFeePercent;
  final double platformFeeAmount;
  final String? platformFeeFormatted;
  final double netPayableAmount;
  final String? netPayableFormatted;
  final double alreadyRequestedAmount;
  final double remainingWithdrawable;
  final String? remainingWithdrawableFormatted;
  final String? campaignImage;
  final BankAccountModel? defaultBankAccount;

  const CampaignWithdrawalPreviewModel({
    required this.withdrawalType,
    required this.campaignId,
    this.campaignCode,
    this.campaignTitle,
    this.campaignDescription,
    required this.isVerified,
    required this.isWithdrawalEligible,
    this.eligibilityReason,
    required this.collectedAmount,
    this.collectedFormatted,
    required this.platformFeePercent,
    required this.platformFeeAmount,
    this.platformFeeFormatted,
    required this.netPayableAmount,
    this.netPayableFormatted,
    required this.alreadyRequestedAmount,
    required this.remainingWithdrawable,
    this.remainingWithdrawableFormatted,
    this.campaignImage,
    this.defaultBankAccount,
  });

  static double _parseDouble(dynamic v) => v is num
      ? v.toDouble()
      : double.tryParse(v?.toString() ?? '0') ?? 0.0;

  factory CampaignWithdrawalPreviewModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> dataMap = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;

    final rawDefaultBank = dataMap['defaultBankAccount'];
    final BankAccountModel? bank = rawDefaultBank is Map
        ? BankAccountModel.fromJson(Map<String, dynamic>.from(rawDefaultBank))
            .copyWith(isSelected: true)
        : null;

    return CampaignWithdrawalPreviewModel(
      withdrawalType: dataMap['withdrawalType']?.toString() ?? 'Campaign',
      campaignId: dataMap['campaignId']?.toString() ?? '',
      campaignCode: dataMap['campaignCode']?.toString(),
      campaignTitle: dataMap['campaignTitle']?.toString(),
      campaignDescription: dataMap['campaignDescription']?.toString(),
      isVerified: dataMap['isVerified'] == true,
      isWithdrawalEligible: dataMap['isWithdrawalEligible'] != false,
      eligibilityReason: dataMap['eligibilityReason']?.toString(),
      collectedAmount: _parseDouble(dataMap['collectedAmount']),
      collectedFormatted: dataMap['collectedFormatted']?.toString(),
      platformFeePercent: _parseDouble(dataMap['platformFeePercent']),
      platformFeeAmount: _parseDouble(dataMap['platformFeeAmount']),
      platformFeeFormatted: dataMap['platformFeeFormatted']?.toString(),
      netPayableAmount: _parseDouble(dataMap['netPayableAmount']),
      netPayableFormatted: dataMap['netPayableFormatted']?.toString(),
      alreadyRequestedAmount: _parseDouble(dataMap['alreadyRequestedAmount']),
      remainingWithdrawable: _parseDouble(dataMap['remainingWithdrawable']),
      remainingWithdrawableFormatted:
          dataMap['remainingWithdrawableFormatted']?.toString(),
      campaignImage:
          (dataMap['campaignImage'] ?? dataMap['imageUrl'])?.toString(),
      defaultBankAccount: bank,
    );
  }
}

class WithdrawalDetailsModel {
  final WithdrawalRequestModel request;
  final String processingMessage;
  final String? utrNumber;
  final List<WithdrawalTimelineStep> timelineSteps;

  const WithdrawalDetailsModel({
    required this.request,
    this.processingMessage =
        'The amount will be transferred to your bank account within 2-5 working days.',
    this.utrNumber,
    this.timelineSteps = const [],
  });

  factory WithdrawalDetailsModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> dataMap = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;

    final request = WithdrawalRequestModel.fromJson(dataMap);
    final rawSteps = dataMap['timelineSteps'];
    final List<WithdrawalTimelineStep> steps = <WithdrawalTimelineStep>[];
    if (rawSteps is List) {
      for (final item in rawSteps.whereType<Map>()) {
        steps.add(
          WithdrawalTimelineStep.fromJson(Map<String, dynamic>.from(item)),
        );
      }
    }

    final rawMsg =
        (dataMap['processingMessage'] ?? dataMap['transferMessage'] ?? json['message'])
            ?.toString()
            .trim();
    final rawUtr = (dataMap['utr'] ?? dataMap['utrNumber'])?.toString().trim();

    return WithdrawalDetailsModel(
      request: request,
      processingMessage: (rawMsg != null &&
              rawMsg.isNotEmpty &&
              rawMsg.toLowerCase() != 'null')
          ? rawMsg
          : 'The amount will be transferred to your bank account within 2-5 working days.',
      utrNumber: (rawUtr != null &&
              rawUtr.isNotEmpty &&
              rawUtr.toLowerCase() != 'null')
          ? rawUtr
          : null,
      timelineSteps: steps,
    );
  }
}
