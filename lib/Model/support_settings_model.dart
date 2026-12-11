class SupportSettingsModel {
  final bool status;
  final String? message;
  final SupportSettingsData? data;

  const SupportSettingsModel({
    required this.status,
    this.message,
    this.data,
  });

  factory SupportSettingsModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'] ?? json['settings'];
    return SupportSettingsModel(
      status: json['status'] != false,
      message: json['message']?.toString(),
      data: rawData is Map
          ? SupportSettingsData.fromJson(Map<String, dynamic>.from(rawData))
          : null,
    );
  }
}

class SupportSettingsData {
  final String? id;
  final String? key;
  final String? helplinePhone;
  final String? supportEmail;
  final String? whatsappNumber;
  final String? operatingHours;
  final String? officeAddress;
  final String? escalationNote;
  final List<SupportFaqItem> faqs;

  const SupportSettingsData({
    this.id,
    this.key,
    this.helplinePhone,
    this.supportEmail,
    this.whatsappNumber,
    this.operatingHours,
    this.officeAddress,
    this.escalationNote,
    this.faqs = const [],
  });

  List<SupportFaqItem> get activeSortedFaqs {
    final active = faqs
        .where(
          (f) => f.isActive && f.question.trim().isNotEmpty && f.answer.trim().isNotEmpty,
        )
        .toList();
    active.sort((a, b) => a.order.compareTo(b.order));
    return active;
  }

  factory SupportSettingsData.fromJson(Map<String, dynamic> json) {
    final rawFaqs = json['faqs'];
    final List<SupportFaqItem> parsedFaqs = [];
    if (rawFaqs is List) {
      for (int i = 0; i < rawFaqs.length; i++) {
        final item = rawFaqs[i];
        if (item is Map) {
          parsedFaqs.add(
            SupportFaqItem.fromJson(
              Map<String, dynamic>.from(item),
              fallbackOrder: i + 1,
            ),
          );
        }
      }
    }

    return SupportSettingsData(
      id: (json['_id'] ?? json['id'])?.toString(),
      key: json['key']?.toString(),
      helplinePhone: json['helplinePhone']?.toString(),
      supportEmail: json['supportEmail']?.toString(),
      whatsappNumber: json['whatsappNumber']?.toString(),
      operatingHours: json['operatingHours']?.toString(),
      officeAddress: json['officeAddress']?.toString(),
      escalationNote: json['escalationNote']?.toString(),
      faqs: parsedFaqs,
    );
  }
}

class SupportFaqItem {
  final String? id;
  final String? sId;
  final String question;
  final String answer;
  final String? category;
  final int order;
  final bool isActive;

  const SupportFaqItem({
    this.id,
    this.sId,
    required this.question,
    required this.answer,
    this.category,
    this.order = 0,
    this.isActive = true,
  });

  String get uniqueKey {
    if (sId != null && sId!.trim().isNotEmpty) return sId!.trim();
    if (id != null && id!.trim().isNotEmpty) return id!.trim();
    return question.trim();
  }

  factory SupportFaqItem.fromJson(
    Map<String, dynamic> json, {
    int fallbackOrder = 0,
  }) {
    final rawOrder = json['order'];
    final int parsedOrder = rawOrder is int
        ? rawOrder
        : int.tryParse(rawOrder?.toString() ?? '') ?? fallbackOrder;

    return SupportFaqItem(
      id: json['id']?.toString(),
      sId: json['_id']?.toString(),
      question: json['question']?.toString() ?? '',
      answer: json['answer']?.toString() ?? '',
      category: json['category']?.toString(),
      order: parsedOrder,
      isActive: json['isActive'] != false,
    );
  }
}
