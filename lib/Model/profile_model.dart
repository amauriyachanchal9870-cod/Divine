import 'dart:convert';
import 'review_model.dart';

bool? _parseBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is String) {
    final lower = value.trim().toLowerCase();
    if (lower == 'true' || lower == '1' || lower == 'yes') return true;
    if (lower == 'false' || lower == '0' || lower == 'no') return false;
  }
  if (value is num) return value != 0;
  return null;
}

class ProfileModel {
  bool? status;
  ProfileData? data;
  bool? isVerified;
  String? verificationStatus;
  String? rejectionReason;

  ProfileModel({
    this.status,
    this.data,
    this.isVerified,
    this.verificationStatus,
    this.rejectionReason,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    // Build a unified dictionary merging top-level json and any data/ngo/user/profile sub-objects
    // so no document, authorityLetter, or form filler fields are ever lost!
    Map<String, dynamic> combined = Map<String, dynamic>.from(json);
    dynamic inner = json['data'] ?? json['ngo'] ?? json['user'] ?? json['profile'];
    if (inner is Map<String, dynamic>) {
      inner.forEach((key, value) {
        if (value != null) {
          combined[key] = value;
        }
      });
    }
    for (var k in ['data', 'ngo', 'user', 'profile', 'documents', 'docs', 'kyc', 'formFiller', 'formFillerDetails', 'fillerDetails']) {
      if (json[k] != null && !combined.containsKey(k)) {
        combined[k] = json[k];
      }
    }

    ProfileData? parsedData = ProfileData.fromJson(combined);
    bool? verified = _parseBool(json['verified']) ?? _parseBool(json['isVerified']) ?? parsedData.isVerified;
    String? statusStr = json['verificationStatus']?.toString() ?? json['verification_status']?.toString() ?? parsedData.verificationStatus;
    if (statusStr == null && verified != null) {
      statusStr = verified ? 'Verified' : 'Pending';
    }
    String? reasonStr = json['rejectionReason']?.toString() ?? json['rejection_reason']?.toString() ?? parsedData.rejectionReason;

    return ProfileModel(
      status: _parseBool(json['status']) ?? true,
      data: parsedData,
      isVerified: verified,
      verificationStatus: statusStr,
      rejectionReason: reasonStr,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['status'] = status;
    map['verified'] = isVerified;
    map['verificationStatus'] = verificationStatus;
    map['rejectionReason'] = rejectionReason;
    if (data != null) {
      map['data'] = data!.toJson();
    }
    return map;
  }
}

class ProfileData {
  String? id;
  String? phone;
  String? role;
  String? gender;
  String? profilePhoto;
  double? walletBalance;
  String? name;
  String? organizationName;
  String? logo;
  double? rating;
  int? reviewCount;
  List<ReviewItem>? reviews;
  String? impactStats;
  String? years;
  String? about;
  String? ourMission;
  String? registeredAddress;
  String? addressCertificate;
  String? authorizedPerson;
  String? designation;
  String? panNumber;
  String? panImage;
  String? tanNumber;
  String? tanImage;
  String? gstNumber;
  String? gstDocument;
  String? registration12A;
  String? certificate12A;
  String? registration80G;
  String? certificate80G;
  bool? hasDarpan;
  String? darpanNumber;
  String? darpanCertificate;
  bool? hasCSR1;
  String? csr1Number;
  String? csr1Certificate;
  bool? hasFCRA;
  String? fcraNumber;
  String? fcraCertificate;
  bool? hasOtherRegistration;
  String? otherRegistrationName;
  String? otherRegistrationCertificate;
  String? bankAccountHolder;
  String? bankName;
  String? bankBranch;
  String? bankAccountNumber;
  String? bankIFSC;
  String? otp;
  String? otpExpiry;
  bool? isProfileComplete;
  String? createdAt;
  String? updatedAt;
  String? email;
  List<dynamic>? couponsClaimed;
  List<dynamic>? followers;
  List<dynamic>? followingNgos;
  List<dynamic>? followingUsers;
  String? referralCode;
  String? referredBy;
  List<dynamic>? searchHistory;
  
  // Newly introduced NGO & Corporate fields
  String? organizationType;
  String? legalName;
  String? websiteUrl;
  String? briefProfile;
  String? isRegisteredNonProfit;
  String? isRegisteredCompany;
  String? csrObligation;
  String? csrAmountSpentPreviousYear;
  dynamic csrFocusAreas;
  dynamic fundingPreferences;
  dynamic csrOfficerDetails;
  dynamic directorsKeyManagement;
  dynamic formFillerDetails;
  String? lastFinancialYearBudget;
  String? donorDatabaseStrength;
  String? employeeStrength;
  dynamic hasCrowdfundedBefore;
  String? crowdfundingPlatformsUsed;
  String? campaignPlanningTimeframe;
  String? purposeOfFundraising;
  dynamic awardsRecognitions;
  dynamic declarations;
  String? cancelledChequeDoc;
  bool? pushNotification;
  dynamic moaAoaDocuments;
  String? authorityLetter;
  String? fillerPan;
  String? fillerAadhar;
  bool? isVerified;
  String? verificationStatus;
  String? rejectionReason;

  String? get panDocument => panImage;
  set panDocument(String? val) => panImage = val;
  String? get tanDocument => tanImage;
  set tanDocument(String? val) => tanImage = val;

  ProfileData({
    this.id,
    this.phone,
    this.role,
    this.gender,
    this.profilePhoto,
    this.walletBalance,
    this.name,
    this.organizationName,
    this.logo,
    this.rating,
    this.reviewCount,
    this.reviews,
    this.impactStats,
    this.years,
    this.about,
    this.ourMission,
    this.registeredAddress,
    this.addressCertificate,
    this.authorizedPerson,
    this.designation,
    this.panNumber,
    this.panImage,
    this.tanNumber,
    this.tanImage,
    this.gstNumber,
    this.gstDocument,
    this.registration12A,
    this.certificate12A,
    this.registration80G,
    this.certificate80G,
    this.hasDarpan,
    this.darpanNumber,
    this.darpanCertificate,
    this.hasCSR1,
    this.csr1Number,
    this.csr1Certificate,
    this.hasFCRA,
    this.fcraNumber,
    this.fcraCertificate,
    this.hasOtherRegistration,
    this.otherRegistrationName,
    this.otherRegistrationCertificate,
    this.bankAccountHolder,
    this.bankName,
    this.bankBranch,
    this.bankAccountNumber,
    this.bankIFSC,
    this.otp,
    this.otpExpiry,
    this.isProfileComplete,
    this.createdAt,
    this.updatedAt,
    this.email,
    this.couponsClaimed,
    this.followers,
    this.followingNgos,
    this.followingUsers,
    this.referralCode,
    this.referredBy,
    this.searchHistory,
    this.organizationType,
    this.legalName,
    this.websiteUrl,
    this.briefProfile,
    this.isRegisteredNonProfit,
    this.isRegisteredCompany,
    this.csrObligation,
    this.csrAmountSpentPreviousYear,
    this.csrFocusAreas,
    this.fundingPreferences,
    this.csrOfficerDetails,
    this.directorsKeyManagement,
    this.formFillerDetails,
    this.lastFinancialYearBudget,
    this.donorDatabaseStrength,
    this.employeeStrength,
    this.hasCrowdfundedBefore,
    this.crowdfundingPlatformsUsed,
    this.campaignPlanningTimeframe,
    this.purposeOfFundraising,
    this.awardsRecognitions,
    this.declarations,
    this.cancelledChequeDoc,
    this.pushNotification,
    this.moaAoaDocuments,
    this.authorityLetter,
    this.fillerPan,
    this.fillerAadhar,
    this.isVerified,
    this.verificationStatus,
    this.rejectionReason,
  });

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? userMap = json['user'] is Map<String, dynamic> ? json['user'] : null;
    Map<String, dynamic>? ngoMap = json['ngo'] is Map<String, dynamic> ? json['ngo'] : null;
    Map<String, dynamic>? profileMap = json['profile'] is Map<String, dynamic> ? json['profile'] : null;
    Map<String, dynamic>? dataMap = json['data'] is Map<String, dynamic> ? json['data'] : null;

    Map<String, dynamic>? docsMap = json['documents'] is Map<String, dynamic>
        ? json['documents']
        : (dataMap?['documents'] is Map<String, dynamic>
            ? dataMap!['documents']
            : (ngoMap?['documents'] is Map<String, dynamic>
                ? ngoMap!['documents']
                : (json['docs'] is Map<String, dynamic>
                    ? json['docs']
                    : (dataMap?['docs'] is Map<String, dynamic> ? dataMap!['docs'] : null))));
    Map<String, dynamic>? kycMap = json['kyc'] is Map<String, dynamic>
        ? json['kyc']
        : (dataMap?['kyc'] is Map<String, dynamic> ? dataMap!['kyc'] : null);
    Map<String, dynamic>? verificationMap = json['verification'] is Map<String, dynamic>
        ? json['verification']
        : (dataMap?['verification'] is Map<String, dynamic> ? dataMap!['verification'] : null);

    Map<String, dynamic>? rawFillerMap;
    dynamic rawFiller = json['formFillerDetails'] ??
        json['formFiller'] ??
        json['fillerDetails'] ??
        json['form_filler'] ??
        dataMap?['formFillerDetails'] ??
        dataMap?['formFiller'] ??
        dataMap?['fillerDetails'] ??
        dataMap?['form_filler'] ??
        ngoMap?['formFillerDetails'] ??
        ngoMap?['formFiller'] ??
        ngoMap?['fillerDetails'] ??
        userMap?['formFillerDetails'] ??
        userMap?['formFiller'] ??
        userMap?['fillerDetails'] ??
        profileMap?['formFillerDetails'] ??
        profileMap?['formFiller'];

    if (rawFiller is String && rawFiller.trim().startsWith('{')) {
      try {
        rawFiller = jsonDecode(rawFiller);
      } catch (_) {}
    }
    if (rawFiller is Map) {
      rawFillerMap = Map<String, dynamic>.from(rawFiller);
    }

    String? parseString(String key, [List<String>? altKeys]) {
      if (json[key] != null && json[key].toString().trim().isNotEmpty) {
        return json[key].toString().trim();
      }
      if (altKeys != null) {
        for (var k in altKeys) {
          if (json[k] != null && json[k].toString().trim().isNotEmpty) {
            return json[k].toString().trim();
          }
        }
      }
      final maps = [userMap, ngoMap, profileMap, dataMap, docsMap, kycMap, verificationMap];
      for (var m in maps) {
        if (m != null) {
          if (m[key] != null && m[key].toString().trim().isNotEmpty) {
            return m[key].toString().trim();
          }
          if (altKeys != null) {
            for (var k in altKeys) {
              if (m[k] != null && m[k].toString().trim().isNotEmpty) {
                return m[k].toString().trim();
              }
            }
          }
        }
      }
      return null;
    }

    bool isDocUrl(dynamic val) {
      if (val == null) return false;
      final s = val.toString().trim();
      if (s.isEmpty) return false;
      if (s.startsWith('http://') || s.startsWith('https://')) return true;
      if (s.contains('/uploads/') || s.contains('/documents/') || s.contains('/files/') || s.contains('/temp/')) return true;
      final lower = s.toLowerCase();
      if (lower.endsWith('.pdf') || lower.endsWith('.jpg') || lower.endsWith('.jpeg') || lower.endsWith('.png') || lower.endsWith('.webp')) return true;
      return false;
    }

    String? parseDoc(String key, [List<String>? altKeys]) {
      final direct = parseString(key, altKeys);
      if (direct != null && direct.isNotEmpty && isDocUrl(direct)) return direct;

      final rawDocsList = json['documents'] is List
          ? json['documents']
          : (dataMap?['documents'] is List
              ? dataMap!['documents']
              : (ngoMap?['documents'] is List
                  ? ngoMap!['documents']
                  : (json['docs'] is List ? json['docs'] : (dataMap?['docs'] is List ? dataMap!['docs'] : null))));
      if (rawDocsList is List) {
        final bool isAuthorityQuery = key.toLowerCase().contains('authority') ||
            (altKeys != null && altKeys.any((k) => k.toLowerCase().contains('authority') || k.toLowerCase().contains('resolution')));
        final bool isMoaQuery = key.toLowerCase().contains('moa') ||
            (altKeys != null && altKeys.any((k) => k.toLowerCase().contains('moa') || k.toLowerCase().contains('deed')));

        for (var item in rawDocsList) {
          if (item is Map) {
            final type = (item['type'] ?? item['name'] ?? item['docType'] ?? item['documentType'] ?? item['category'] ?? item['title'] ?? '')
                .toString()
                .toLowerCase();
            final itemUrl = (item['url'] ?? item['file'] ?? item['document'] ?? item['path'] ?? item['image'] ?? item['docUrl'] ?? item['link'] ?? '')
                .toString()
                .toLowerCase();

            final targetKey = key.toLowerCase();
            bool matches = type.contains(targetKey) || itemUrl.contains(targetKey);
            if (!matches && altKeys != null) {
              for (var ak in altKeys) {
                if (type.contains(ak.toLowerCase()) || itemUrl.contains(ak.toLowerCase())) {
                  matches = true;
                  break;
                }
              }
            }
            if (!matches && isAuthorityQuery) {
              if (type.contains('authority') || type.contains('resolution') || type.contains('board') || type.contains('represent') ||
                  itemUrl.contains('authority') || itemUrl.contains('resolution') || itemUrl.contains('board')) {
                matches = true;
              }
            }
            if (!matches && isMoaQuery) {
              if (type.contains('moa') || type.contains('aoa') || type.contains('trust') || type.contains('byelaw') || type.contains('deed') ||
                  itemUrl.contains('moa') || itemUrl.contains('aoa') || itemUrl.contains('trust') || itemUrl.contains('deed')) {
                matches = true;
              }
            }
            if (matches) {
              final url = item['url'] ?? item['file'] ?? item['document'] ?? item['path'] ?? item['image'] ?? item['docUrl'] ?? item['link'];
              if (url != null && url.toString().trim().isNotEmpty) {
                return url.toString().trim();
              }
            }
          } else if (item is String && isDocUrl(item)) {
            final lower = item.toLowerCase();
            if (isAuthorityQuery && (lower.contains('authority') || lower.contains('resolution') || lower.contains('board') || lower.contains('represent'))) {
              return item.trim();
            }
            if (isMoaQuery && (lower.contains('moa') || lower.contains('aoa') || lower.contains('trust') || lower.contains('deed') || lower.contains('byelaw'))) {
              return item.trim();
            }
          }
        }
      }
      return (direct != null && direct.isNotEmpty) ? direct : null;
    }

    int? parseInt(String key, [List<String>? altKeys]) {
      if (json[key] != null && json[key] is num) {
        return (json[key] as num).toInt();
      }
      if (json[key] != null) {
        final parsed = int.tryParse(json[key].toString().trim());
        if (parsed != null) return parsed;
      }
      if (altKeys != null) {
        for (var k in altKeys) {
          if (json[k] != null && json[k] is num) {
            return (json[k] as num).toInt();
          }
          if (json[k] != null) {
            final parsed = int.tryParse(json[key].toString().trim());
            if (parsed != null) return parsed;
          }
        }
      }
      final maps = [userMap, ngoMap, profileMap, dataMap];
      for (var m in maps) {
        if (m != null) {
          if (m[key] != null && m[key] is num) {
            return (m[key] as num).toInt();
          }
          if (m[key] != null) {
            final parsed = int.tryParse(m[key].toString().trim());
            if (parsed != null) return parsed;
          }
          if (altKeys != null) {
            for (var k in altKeys) {
              if (m[k] != null && m[k] is num) {
                return (m[k] as num).toInt();
              }
              if (m[k] != null) {
                final parsed = int.tryParse(m[k].toString().trim());
                if (parsed != null) return parsed;
              }
            }
          }
        }
      }
      return null;
    }

    double? parseDouble(String key, [List<String>? altKeys]) {
      if (json[key] != null && json[key] is num) {
        return (json[key] as num).toDouble();
      }
      if (json[key] != null) {
        final parsed = double.tryParse(json[key].toString().trim());
        if (parsed != null) return parsed;
      }
      if (altKeys != null) {
        for (var k in altKeys) {
          if (json[k] != null && json[k] is num) {
            return (json[k] as num).toDouble();
          }
          if (json[k] != null) {
            final parsed = double.tryParse(json[key].toString().trim());
            if (parsed != null) return parsed;
          }
        }
      }
      final maps = [userMap, ngoMap, profileMap, dataMap];
      for (var m in maps) {
        if (m != null) {
          if (m[key] != null && m[key] is num) {
            return (m[key] as num).toDouble();
          }
          if (m[key] != null) {
            final parsed = double.tryParse(m[key].toString().trim());
            if (parsed != null) return parsed;
          }
          if (altKeys != null) {
            for (var k in altKeys) {
              if (m[k] != null && m[k] is num) {
                return (m[k] as num).toDouble();
              }
              if (m[k] != null) {
                final parsed = double.tryParse(m[k].toString().trim());
                if (parsed != null) return parsed;
              }
            }
          }
        }
      }
      return null;
    }

    bool? parseBoolVal(String key, [List<String>? altKeys]) {
      if (json[key] != null) {
        return _parseBool(json[key]);
      }
      if (altKeys != null) {
        for (var k in altKeys) {
          if (json[k] != null) {
            return _parseBool(json[k]);
          }
        }
      }
      final maps = [userMap, ngoMap, profileMap, dataMap];
      for (var m in maps) {
        if (m != null) {
          if (m[key] != null) {
            return _parseBool(m[key]);
          }
          if (altKeys != null) {
            for (var k in altKeys) {
              if (m[k] != null) {
                return _parseBool(m[k]);
              }
            }
          }
        }
      }
      return null;
    }

    List<dynamic>? parseList(String key, [List<String>? altKeys]) {
      if (json[key] != null && json[key] is List) {
        return List<dynamic>.from(json[key]);
      }
      if (altKeys != null) {
        for (var k in altKeys) {
          if (json[k] != null && json[k] is List) {
            return List<dynamic>.from(json[k]);
          }
        }
      }
      final maps = [userMap, ngoMap, profileMap, dataMap];
      for (var m in maps) {
        if (m != null) {
          if (m[key] != null && m[key] is List) {
            return List<dynamic>.from(m[key]);
          }
          if (altKeys != null) {
            for (var k in altKeys) {
              if (m[k] != null && m[k] is List) {
                return List<dynamic>.from(m[k]);
              }
            }
          }
        }
      }
      return null;
    }

    List<ReviewItem>? parseReviews(String key, [List<String>? altKeys]) {
      final list = parseList(key, altKeys);
      if (list != null) {
        return list
            .whereType<Map<String, dynamic>>()
            .map((x) => ReviewItem.fromJson(x))
            .toList();
      }
      return null;
    }

    final parsedPhoto = parseString('profilePhoto', ['profile_photo', 'logo', 'logoUrl', 'logo_url', 'photoUrl', 'photo_url', 'avatar', 'photo', 'imageUrl', 'image', 'userImage', 'profileImage', 'ngoLogo', 'user_image', 'userLogo']);
    final parsedLogo = parseString('logo', ['profilePhoto', 'profile_photo', 'logoUrl', 'logo_url', 'photoUrl', 'photo_url', 'avatar', 'photo', 'imageUrl', 'image', 'userImage', 'profileImage', 'ngoLogo', 'user_image', 'userLogo']);
    final resolvedPhoto = parsedPhoto ?? parsedLogo;
    final resolvedLogo = parsedLogo ?? parsedPhoto;

    List<String> resolveMoaDocuments() {
      final List<String> result = [];
      void addUrl(dynamic item) {
        if (item == null) return;
        if (item is String) {
          final s = item.trim();
          if (s.isEmpty) return;
          if (s.startsWith('[') && s.endsWith(']')) {
            try {
              final decoded = jsonDecode(s);
              if (decoded is List) {
                for (var d in decoded) {
                  addUrl(d);
                }
                return;
              }
            } catch (_) {}
          }
          if (s.startsWith('{') && s.endsWith('}')) {
            try {
              final decoded = jsonDecode(s);
              if (decoded is Map) {
                addUrl(decoded);
                return;
              }
            } catch (_) {}
          }
          if (s.contains(',') && !s.startsWith('http')) {
            for (var part in s.split(',')) {
              addUrl(part.trim());
            }
            return;
          }
          result.add(s);
        } else if (item is Map) {
          final url = item['url'] ?? item['file'] ?? item['path'] ?? item['document'] ?? item['image'] ?? item['docUrl'] ?? item['link'] ?? item['location'];
          if (url != null && url.toString().trim().isNotEmpty) {
            result.add(url.toString().trim());
          }
        } else if (item is List) {
          for (var sub in item) {
            addUrl(sub);
          }
        }
      }

      final moaKeys = [
        'moaAoaDocs',
        'moa_aoa_docs',
        'moaAoaDoc',
        'moa_aoa_doc',
        'moaAoaDocuments',
        'moaDocuments',
        'moaAoa',
        'moa',
        'trustDeedDocuments',
        'trustDeed',
        'societyByelaws',
        'byelaws',
        'aoa',
        'moa_aoa_documents',
        'moa_documents',
        'moaDoc',
        'moaDocs',
        'moa_aoa',
        'moa_file',
        'moaFiles',
        'trust_deed',
        'society_byelaws',
        'moaCertificate',
        'moa_certificate',
        'moaDocument',
        'moa_document',
        'aoaDocument',
        'aoa_document',
        'trustDeedDoc',
        'trust_deed_doc',
        'byelawsDoc',
        'byelaws_doc',
      ];
      final mapsForMoa = [json, dataMap, ngoMap, userMap, profileMap, docsMap, kycMap];
      for (var m in mapsForMoa) {
        if (m != null) {
          for (var k in moaKeys) {
            if (m[k] != null) {
              addUrl(m[k]);
            }
          }
        }
      }

      final rawDocsList = json['documents'] is List
          ? json['documents']
          : (dataMap?['documents'] is List
              ? dataMap!['documents']
              : (ngoMap?['documents'] is List
                  ? ngoMap!['documents']
                  : (json['docs'] is List ? json['docs'] : (dataMap?['docs'] is List ? dataMap!['docs'] : null))));
      if (rawDocsList is List) {
        for (var d in rawDocsList) {
          if (d is Map) {
            final type = (d['type'] ?? d['name'] ?? d['docType'] ?? d['documentType'] ?? d['category'] ?? d['title'] ?? '').toString().toLowerCase();
            final docUrl = (d['url'] ?? d['file'] ?? d['path'] ?? d['document'] ?? d['image'] ?? d['docUrl'] ?? '').toString().toLowerCase();
            if (type.contains('moa') || type.contains('aoa') || type.contains('trust') || type.contains('byelaw') || type.contains('deed') ||
                docUrl.contains('moa') || docUrl.contains('aoa') || docUrl.contains('trust') || docUrl.contains('byelaw') || docUrl.contains('deed')) {
              final url = d['url'] ?? d['file'] ?? d['path'] ?? d['document'] ?? d['image'] ?? d['docUrl'];
              if (url != null && url.toString().trim().isNotEmpty) {
                result.add(url.toString().trim());
              }
            }
          } else if (d is String && isDocUrl(d)) {
            final lower = d.toLowerCase();
            if (lower.contains('moa') || lower.contains('aoa') || lower.contains('trust') || lower.contains('byelaw') || lower.contains('deed')) {
              result.add(d.trim());
            }
          }
        }
      }

      return result.toSet().toList();
    }

    final String? directPanNum = parseString('panNumber', ['pan_number', 'panNo']);
    final String? directPanDoc = parseDoc('panImage', [
      'panDocument',
      'panDoc',
      'panCertificate',
      'panCard',
      'panFile',
      'panDocFile',
      'panUrl',
      'pan_document',
      'pan_image',
      'pan_doc',
    ]);
    final String? genericPan = parseString('pan');
    final String? resolvedPanNumber = directPanNum ?? (genericPan != null && !isDocUrl(genericPan) ? genericPan : null);
    final String? resolvedPanImage = directPanDoc ?? (genericPan != null && isDocUrl(genericPan) ? genericPan : null);

    final String? directTanNum = parseString('tanNumber', ['tan_number', 'tanNo']);
    final String? directTanDoc = parseDoc('tanImage', [
      'tanDocument',
      'tanDoc',
      'tanCertificate',
      'tanCard',
      'tanFile',
      'tanDocFile',
      'tanUrl',
      'tan_document',
      'tan_image',
      'tan_doc',
    ]);
    final String? genericTan = parseString('tan');
    final String? resolvedTanNumber = directTanNum ?? (genericTan != null && !isDocUrl(genericTan) ? genericTan : null);
    final String? resolvedTanImage = directTanDoc ?? (genericTan != null && isDocUrl(genericTan) ? genericTan : null);

    Map<String, dynamic> resolvedFillerMap = {};
    if (rawFillerMap != null) {
      resolvedFillerMap.addAll(rawFillerMap);
    }

    final fillerName = (resolvedFillerMap['name']?.toString().trim().isNotEmpty == true)
        ? resolvedFillerMap['name'].toString().trim()
        : parseString('authorizedPerson', ['contactPerson', 'fillerName', 'name']);

    final fillerDesignation = (resolvedFillerMap['designationRole']?.toString().trim().isNotEmpty == true)
        ? resolvedFillerMap['designationRole'].toString().trim()
        : ((resolvedFillerMap['designation']?.toString().trim().isNotEmpty == true)
            ? resolvedFillerMap['designation'].toString().trim()
            : parseString('designation', ['designationRole', 'fillerDesignation']));

    final fillerPhone = (resolvedFillerMap['phone']?.toString().trim().isNotEmpty == true)
        ? resolvedFillerMap['phone'].toString().trim()
        : parseString('phone', ['mobile', 'phoneNumber', 'contactNumber', 'contact', 'fillerPhone']);

    final fillerEmail = (resolvedFillerMap['email']?.toString().trim().isNotEmpty == true)
        ? resolvedFillerMap['email'].toString().trim()
        : parseString('email', ['userEmail', 'contactEmail', 'fillerEmail']);

    final fillerPanVal = (resolvedFillerMap['pan']?.toString().trim().isNotEmpty == true)
        ? resolvedFillerMap['pan'].toString().trim()
        : ((resolvedFillerMap['panNumber']?.toString().trim().isNotEmpty == true)
            ? resolvedFillerMap['panNumber'].toString().trim()
            : ((resolvedFillerMap['panNo']?.toString().trim().isNotEmpty == true)
                ? resolvedFillerMap['panNo'].toString().trim()
                : ((resolvedFillerMap['fillerPan']?.toString().trim().isNotEmpty == true)
                    ? resolvedFillerMap['fillerPan'].toString().trim()
                    : ((resolvedFillerMap['panCard']?.toString().trim().isNotEmpty == true)
                        ? resolvedFillerMap['panCard'].toString().trim()
                        : parseString('fillerPan', ['fillerPanNumber', 'panNumber', 'pan', 'filler_pan', 'personPan', 'formFillerPan'])))));

    final fillerAadharVal = (resolvedFillerMap['aadharId']?.toString().trim().isNotEmpty == true)
        ? resolvedFillerMap['aadharId'].toString().trim()
        : ((resolvedFillerMap['aadhar']?.toString().trim().isNotEmpty == true)
            ? resolvedFillerMap['aadhar'].toString().trim()
            : ((resolvedFillerMap['aadharNumber']?.toString().trim().isNotEmpty == true)
                ? resolvedFillerMap['aadharNumber'].toString().trim()
                : ((resolvedFillerMap['aadharNo']?.toString().trim().isNotEmpty == true)
                    ? resolvedFillerMap['aadharNo'].toString().trim()
                    : ((resolvedFillerMap['fillerAadhar']?.toString().trim().isNotEmpty == true)
                        ? resolvedFillerMap['fillerAadhar'].toString().trim()
                        : ((resolvedFillerMap['idNumber']?.toString().trim().isNotEmpty == true)
                            ? resolvedFillerMap['idNumber'].toString().trim()
                            : parseString('fillerAadhar', ['fillerAadharId', 'aadharId', 'aadhar', 'aadharNumber', 'filler_aadhar', 'personAadhar', 'formFillerAadhar']))))));

    final fillerAuthLetter = (resolvedFillerMap['authorityLetter']?.toString().trim().isNotEmpty == true)
        ? resolvedFillerMap['authorityLetter'].toString().trim()
        : ((resolvedFillerMap['authorityLetterDoc']?.toString().trim().isNotEmpty == true)
            ? resolvedFillerMap['authorityLetterDoc'].toString().trim()
            : ((resolvedFillerMap['authorityLetterImage']?.toString().trim().isNotEmpty == true)
                ? resolvedFillerMap['authorityLetterImage'].toString().trim()
                : ((resolvedFillerMap['boardResolution']?.toString().trim().isNotEmpty == true)
                    ? resolvedFillerMap['boardResolution'].toString().trim()
                    : ((resolvedFillerMap['authorityDocument']?.toString().trim().isNotEmpty == true)
                        ? resolvedFillerMap['authorityDocument'].toString().trim()
                        : ((resolvedFillerMap['authorityLetterUrl']?.toString().trim().isNotEmpty == true)
                            ? resolvedFillerMap['authorityLetterUrl'].toString().trim()
                            : ((resolvedFillerMap['letterOfAuthority']?.toString().trim().isNotEmpty == true)
                                ? resolvedFillerMap['letterOfAuthority'].toString().trim()
                                : ((resolvedFillerMap['board_resolution']?.toString().trim().isNotEmpty == true)
                                    ? resolvedFillerMap['board_resolution'].toString().trim()
                                    : parseDoc('authorityLetter', [
                                        'authorityLetterImage',
                                        'authorityLetterDoc',
                                        'boardResolution',
                                        'board_resolution',
                                        'authorityDocument',
                                        'authorityLetterUrl',
                                        'letterOfAuthority',
                                        'authority_letter',
                                        'authorizationLetter',
                                        'authorityToRepresent',
                                        'authority_to_represent',
                                        'representationLetter',
                                        'boardResolutionDoc',
                                        'board_resolution_doc',
                                      ]))))))));

    if (fillerName != null && fillerName.isNotEmpty) resolvedFillerMap['name'] = fillerName;
    if (fillerDesignation != null && fillerDesignation.isNotEmpty) {
      resolvedFillerMap['designationRole'] = fillerDesignation;
      resolvedFillerMap['designation'] = fillerDesignation;
    }
    if (fillerPhone != null && fillerPhone.isNotEmpty) resolvedFillerMap['phone'] = fillerPhone;
    if (fillerEmail != null && fillerEmail.isNotEmpty) resolvedFillerMap['email'] = fillerEmail;
    if (fillerPanVal != null && fillerPanVal.isNotEmpty) {
      resolvedFillerMap['pan'] = fillerPanVal;
      resolvedFillerMap['panNumber'] = fillerPanVal;
      resolvedFillerMap['fillerPan'] = fillerPanVal;
    }
    if (fillerAadharVal != null && fillerAadharVal.isNotEmpty) {
      resolvedFillerMap['aadharId'] = fillerAadharVal;
      resolvedFillerMap['aadhar'] = fillerAadharVal;
      resolvedFillerMap['aadharNumber'] = fillerAadharVal;
      resolvedFillerMap['fillerAadhar'] = fillerAadharVal;
    }
    if (fillerAuthLetter != null && fillerAuthLetter.isNotEmpty) {
      resolvedFillerMap['authorityLetter'] = fillerAuthLetter;
      resolvedFillerMap['authorityLetterDoc'] = fillerAuthLetter;
      resolvedFillerMap['authorityLetterImage'] = fillerAuthLetter;
      resolvedFillerMap['authorityLetterUrl'] = fillerAuthLetter;
      resolvedFillerMap['boardResolution'] = fillerAuthLetter;
      resolvedFillerMap['authorityDocument'] = fillerAuthLetter;
    }

    final resolvedMoaList = resolveMoaDocuments();

    final String? rawReg12A = parseString('registration12A', [
      'registration12a',
      'registration_12a',
      'certificate12ANumber',
      'certificate12aNumber',
      'cert12aNumber',
      'cert12ANumber',
      'cert12a_number',
      'number12A',
      'number12a',
      'reg12A',
      'reg12a',
      'reg_12a',
      'twelveANumber',
      'twelveARegistrationNumber',
      'registrationNumber12A',
      'cert12a',
      'cert12A',
    ]);
    final String? rawCert12A = parseDoc('certificate12A', [
      'certificate12a',
      'cert12aImage',
      'cert12aDoc',
      'certificate12aDoc',
      'registration12ADocument',
      'registration12aDocument',
      'cert12aFile',
      'doc12A',
      'doc12a',
    ]);

    String? resolved12ANumber = (rawReg12A != null && !isDocUrl(rawReg12A)) ? rawReg12A : null;
    String? resolved12ACert = rawCert12A ?? ((rawReg12A != null && isDocUrl(rawReg12A)) ? rawReg12A : null);

    final String? rawReg80G = parseString('registration80G', [
      'registration80g',
      'registration_80g',
      'certificate80GNumber',
      'certificate80gNumber',
      'cert80gNumber',
      'cert80GNumber',
      'cert80g_number',
      'number80G',
      'number80g',
      'reg80G',
      'reg80g',
      'reg_80g',
      'eightyGNumber',
      'eightyGRegistrationNumber',
      'registrationNumber80G',
      'cert80g',
      'cert80G',
    ]);
    final String? rawCert80G = parseDoc('certificate80G', [
      'certificate80g',
      'cert80gImage',
      'cert80gDoc',
      'certificate80gDoc',
      'registration80GDocument',
      'registration80gDocument',
      'cert80gFile',
      'doc80G',
      'doc80g',
    ]);

    String? resolved80GNumber = (rawReg80G != null && !isDocUrl(rawReg80G)) ? rawReg80G : null;
    String? resolved80GCert = rawCert80G ?? ((rawReg80G != null && isDocUrl(rawReg80G)) ? rawReg80G : null);

    final rawDocsList = json['documents'] is List
        ? json['documents']
        : (dataMap?['documents'] is List
            ? dataMap!['documents']
            : (ngoMap?['documents'] is List
                ? ngoMap!['documents']
                : (json['docs'] is List ? json['docs'] : (dataMap?['docs'] is List ? dataMap!['docs'] : null))));
    if ((resolved12ANumber == null || resolved12ACert == null || resolved80GNumber == null || resolved80GCert == null) && rawDocsList is List) {
      for (var d in rawDocsList) {
        if (d is Map) {
          final type = (d['type'] ?? d['name'] ?? d['docType'] ?? d['documentType'] ?? d['category'] ?? d['title'] ?? '').toString().toLowerCase();
          final numVal = d['number'] ?? d['regNumber'] ?? d['registrationNumber'] ?? d['certificateNumber'] ?? d['certNumber'];
          final urlVal = d['url'] ?? d['file'] ?? d['path'] ?? d['document'] ?? d['image'] ?? d['docUrl'];

          if (type.contains('12a') || type.contains('twelve')) {
            if (resolved12ANumber == null && numVal != null && numVal.toString().trim().isNotEmpty && !isDocUrl(numVal.toString())) {
              resolved12ANumber = numVal.toString().trim();
            }
            if (resolved12ACert == null && urlVal != null && urlVal.toString().trim().isNotEmpty) {
              resolved12ACert = urlVal.toString().trim();
            }
          }
          if (type.contains('80g') || type.contains('eighty')) {
            if (resolved80GNumber == null && numVal != null && numVal.toString().trim().isNotEmpty && !isDocUrl(numVal.toString())) {
              resolved80GNumber = numVal.toString().trim();
            }
            if (resolved80GCert == null && urlVal != null && urlVal.toString().trim().isNotEmpty) {
              resolved80GCert = urlVal.toString().trim();
            }
          }
        }
      }
    }

    return ProfileData(
      id: parseString('_id', ['id']),
      phone: parseString('phone', ['mobile', 'phoneNumber', 'contactNumber', 'contact']),
      role: parseString('role', ['userRole', 'type', 'accountType']),
      gender: parseString('gender'),
      profilePhoto: resolvedPhoto,
      walletBalance: parseDouble('walletBalance', ['balance', 'wallet_balance', 'walletAmount', 'availableBalance']),
      name: parseString('name', ['fullName', 'userName', 'ownerName']),
      organizationName: parseString('organizationName', ['orgName', 'ngoName', 'companyName']),
      logo: resolvedLogo,
      rating: parseDouble('rating'),
      reviewCount: parseInt('reviewCount', ['totalReviews', 'reviewsCount']),
      reviews: parseReviews('reviews'),
      impactStats: parseString('impactStats', ['impact']),
      years: parseString('years', ['yearsOfExperience', 'experience']),
      about: parseString('about', ['description']),
      ourMission: parseString('ourMission', ['mission']),
      registeredAddress: parseString('registeredAddress', ['address', 'location']),
      addressCertificate: parseDoc('addressCertificate', ['registrationCertificate', 'addressDoc', 'registrationDoc', 'certificate']),
      authorizedPerson: fillerName,
      designation: fillerDesignation,
      panNumber: resolvedPanNumber,
      panImage: resolvedPanImage,
      tanNumber: resolvedTanNumber,
      tanImage: resolvedTanImage,
      gstNumber: parseString('gstNumber', ['gst', 'gstin']),
      gstDocument: parseDoc('gstDocument', ['gstDoc', 'gstImage', 'gstCertificate']),
      registration12A: resolved12ANumber,
      certificate12A: resolved12ACert,
      registration80G: resolved80GNumber,
      certificate80G: resolved80GCert,
      hasDarpan: parseBoolVal('hasDarpan'),
      darpanNumber: parseString('darpanNumber'),
      darpanCertificate: parseDoc('darpanCertificate', ['darpanImage', 'darpanDoc', 'darpanDocFile']),
      hasCSR1: parseBoolVal('hasCSR1'),
      csr1Number: parseString('csr1Number'),
      csr1Certificate: parseDoc('csr1Certificate', ['csr1Image', 'csr1Doc', 'csr1DocFile']),
      hasFCRA: parseBoolVal('hasFCRA'),
      fcraNumber: parseString('fcraNumber'),
      fcraCertificate: parseDoc('fcraCertificate', ['fcraImage', 'fcraDoc', 'fcraDocFile']),
      hasOtherRegistration: parseBoolVal('hasOtherRegistration'),
      otherRegistrationName: parseString('otherRegistrationName'),
      otherRegistrationCertificate: parseDoc('otherRegistrationCertificate'),
      bankAccountHolder: parseString('bankAccountHolder', ['holderName', 'accountHolderName', 'accountName']),
      bankName: parseString('bankName'),
      bankBranch: parseString('bankBranch', ['branchAddress']),
      bankAccountNumber: parseString('bankAccountNumber', ['accountNumber', 'accountNo']),
      bankIFSC: parseString('bankIFSC', ['ifscCode', 'ifsc']),
      otp: parseString('otp'),
      otpExpiry: parseString('otpExpiry'),
      isProfileComplete: parseBoolVal('isProfileComplete'),
      createdAt: parseString('createdAt'),
      updatedAt: parseString('updatedAt'),
      email: parseString('email', ['userEmail', 'contactEmail']),
      couponsClaimed: parseList('couponsClaimed'),
      followers: parseList('followers'),
      followingNgos: parseList('followingNgos'),
      followingUsers: parseList('followingUsers'),
      referralCode: parseString('referralCode'),
      referredBy: parseString('referredBy'),
      searchHistory: parseList('searchHistory'),
      organizationType: parseString('organizationType'),
      legalName: parseString('legalName'),
      websiteUrl: parseString('websiteUrl', ['website']),
      briefProfile: parseString('briefProfile', ['description']),
      isRegisteredNonProfit: parseString('isRegisteredNonProfit'),
      isRegisteredCompany: parseString('isRegisteredCompany', ['companyRegistrationType', 'companyType']) ??
          (parseString('organizationType')?.toLowerCase() == 'corporate' ? parseString('isRegisteredNonProfit') : null),
      csrObligation: parseString('csrObligation'),
      csrAmountSpentPreviousYear: parseString('csrAmountSpentPreviousYear', ['csrAmountSpent']),
      csrFocusAreas: json['csrFocusAreas'] ?? userMap?['csrFocusAreas'] ?? ngoMap?['csrFocusAreas'] ?? dataMap?['csrFocusAreas'],
      fundingPreferences: json['fundingPreferences'] ?? json['fundingPreference'] ?? userMap?['fundingPreferences'] ?? userMap?['fundingPreference'] ?? ngoMap?['fundingPreferences'] ?? ngoMap?['fundingPreference'] ?? dataMap?['fundingPreferences'],
      csrOfficerDetails: json['csrOfficerDetails'] ?? json['csrOfficer'] ?? userMap?['csrOfficerDetails'] ?? userMap?['csrOfficer'] ?? ngoMap?['csrOfficerDetails'] ?? ngoMap?['csrOfficer'] ?? dataMap?['csrOfficerDetails'],
      directorsKeyManagement: json['directorsKeyManagement'] ?? json['leadership'] ?? json['officials'] ?? userMap?['directorsKeyManagement'] ?? userMap?['leadership'] ?? userMap?['officials'] ?? ngoMap?['directorsKeyManagement'] ?? ngoMap?['leadership'] ?? ngoMap?['officials'] ?? dataMap?['directorsKeyManagement'],
      formFillerDetails: resolvedFillerMap.isNotEmpty ? resolvedFillerMap : null,
      lastFinancialYearBudget: parseString('lastFinancialYearBudget', ['budget']),
      donorDatabaseStrength: parseString('donorDatabaseStrength', ['donorStrength']),
      employeeStrength: parseString('employeeStrength'),
      hasCrowdfundedBefore: json['hasCrowdfundedBefore'] ?? userMap?['hasCrowdfundedBefore'] ?? ngoMap?['hasCrowdfundedBefore'] ?? dataMap?['hasCrowdfundedBefore'],
      crowdfundingPlatformsUsed: parseString('crowdfundingPlatformsUsed', ['crowdfundingPlatform']),
      campaignPlanningTimeframe: parseString('campaignPlanningTimeframe', ['timeframe']),
      purposeOfFundraising: parseString('purposeOfFundraising', ['causesSupported']),
      awardsRecognitions: json['awardsRecognitions'] ?? json['awards'] ?? userMap?['awardsRecognitions'] ?? userMap?['awards'] ?? ngoMap?['awardsRecognitions'] ?? ngoMap?['awards'] ?? dataMap?['awardsRecognitions'],
      declarations: json['declarations'] ?? json['complianceDeclarations'] ?? userMap?['declarations'] ?? userMap?['complianceDeclarations'] ?? ngoMap?['declarations'] ?? dataMap?['declarations'],
      cancelledChequeDoc: parseDoc('cancelledChequeDoc', ['cancelledCheque', 'chequeDoc', 'passbookImage', 'passbookDoc']),
      pushNotification: parseBoolVal('pushNotification'),
      moaAoaDocuments: resolvedMoaList.isNotEmpty
          ? resolvedMoaList
          : (json['moaAoaDocs'] ?? json['moa_aoa_docs'] ?? json['moaAoaDocuments'] ?? json['moaDocuments'] ?? json['trustDeedDocuments']),
      authorityLetter: fillerAuthLetter,
      fillerPan: fillerPanVal,
      fillerAadhar: fillerAadharVal,
      isVerified: parseBoolVal('verified', ['isVerified']),
      verificationStatus: parseString('verificationStatus', ['verification_status']),
      rejectionReason: parseString('rejectionReason', ['rejection_reason']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'phone': phone,
      'role': role,
      'gender': gender,
      'profilePhoto': profilePhoto,
      'walletBalance': walletBalance,
      'name': name,
      'organizationName': organizationName,
      'logo': logo,
      'rating': rating,
      'reviewCount': reviewCount,
      'reviews': reviews?.map((x) => x.toJson()).toList(),
      'impactStats': impactStats,
      'years': years,
      'about': about,
      'ourMission': ourMission,
      'registeredAddress': registeredAddress,
      'addressCertificate': addressCertificate,
      'authorizedPerson': authorizedPerson,
      'designation': designation,
      'panNumber': panNumber,
      'panImage': panImage,
      'panDocument': panImage,
      'tanNumber': tanNumber,
      'tanImage': tanImage,
      'tanDocument': tanImage,
      'gstNumber': gstNumber,
      'gstDocument': gstDocument,
      'registration12A': registration12A,
      'registration12a': registration12A,
      'certificate12A': certificate12A,
      'certificate12a': certificate12A,
      'registration80G': registration80G,
      'registration80g': registration80G,
      'certificate80G': certificate80G,
      'certificate80g': certificate80G,
      'hasDarpan': hasDarpan,
      'darpanNumber': darpanNumber,
      'darpanCertificate': darpanCertificate,
      'hasCSR1': hasCSR1,
      'csr1Number': csr1Number,
      'csr1Certificate': csr1Certificate,
      'hasFCRA': hasFCRA,
      'fcraNumber': fcraNumber,
      'fcraCertificate': fcraCertificate,
      'hasOtherRegistration': hasOtherRegistration,
      'otherRegistrationName': otherRegistrationName,
      'otherRegistrationCertificate': otherRegistrationCertificate,
      'bankAccountHolder': bankAccountHolder,
      'bankName': bankName,
      'bankBranch': bankBranch,
      'bankAccountNumber': bankAccountNumber,
      'bankIFSC': bankIFSC,
      'otp': otp,
      'otpExpiry': otpExpiry,
      'isProfileComplete': isProfileComplete,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'email': email,
      'couponsClaimed': couponsClaimed,
      'followers': followers,
      'followingNgos': followingNgos,
      'followingUsers': followingUsers,
      'referralCode': referralCode,
      'referredBy': referredBy,
      'searchHistory': searchHistory,
      'organizationType': organizationType,
      'legalName': legalName,
      'websiteUrl': websiteUrl,
      'briefProfile': briefProfile,
      'isRegisteredNonProfit': isRegisteredNonProfit,
      'isRegisteredCompany': isRegisteredCompany,
      'csrObligation': csrObligation,
      'csrAmountSpentPreviousYear': csrAmountSpentPreviousYear,
      'csrFocusAreas': csrFocusAreas,
      'fundingPreferences': fundingPreferences,
      'csrOfficerDetails': csrOfficerDetails,
      'directorsKeyManagement': directorsKeyManagement,
      'formFillerDetails': formFillerDetails,
      'formFiller': formFillerDetails,
      'lastFinancialYearBudget': lastFinancialYearBudget,
      'donorDatabaseStrength': donorDatabaseStrength,
      'employeeStrength': employeeStrength,
      'hasCrowdfundedBefore': hasCrowdfundedBefore,
      'crowdfundingPlatformsUsed': crowdfundingPlatformsUsed,
      'campaignPlanningTimeframe': campaignPlanningTimeframe,
      'purposeOfFundraising': purposeOfFundraising,
      'awardsRecognitions': awardsRecognitions,
      'declarations': declarations,
      'cancelledChequeDoc': cancelledChequeDoc,
      'pushNotification': pushNotification,
      'moaAoaDocs': moaAoaDocuments,
      'moa_aoa_docs': moaAoaDocuments,
      'moaAoaDocuments': moaAoaDocuments,
      'moaDocuments': moaAoaDocuments,
      'trustDeedDocuments': moaAoaDocuments,
      'moa': moaAoaDocuments,
      'authorityLetter': authorityLetter,
      'authorityLetterDoc': authorityLetter,
      'authorityLetterImage': authorityLetter,
      'boardResolution': authorityLetter,
      'authorityDocument': authorityLetter,
      'fillerPan': fillerPan,
      'fillerAadhar': fillerAadhar,
      'isVerified': isVerified,
      'verified': isVerified,
      'verificationStatus': verificationStatus,
      'rejectionReason': rejectionReason,
    };
  }
}
