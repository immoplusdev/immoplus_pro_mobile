// Modèles du parrainage professionnel (`/v2/pro/referrals/...`).
// Parsing tolérant : un champ absent ou inattendu ne casse jamais l'UI.

int _toInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse('$value') ?? double.tryParse('$value')?.round() ?? 0;
}

int? _toNullableInt(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse('$value') ?? double.tryParse('$value')?.round();
}

DateTime? _toDate(Object? value) =>
    value == null ? null : DateTime.tryParse(value.toString())?.toLocal();

Map<String, dynamic> _unwrapData(Map<String, dynamic> json) {
  final data = json['data'];
  if (data is Map<String, dynamic>) return data;
  if (data is Map) return Map<String, dynamic>.from(data);
  return json;
}

enum ProReferralStatus {
  pending('PENDING'),
  qualified('QUALIFIED'),
  credited('CREDITED'),
  reversed('REVERSED'),
  notReferred('NOT_REFERRED'),
  unknown('UNKNOWN');

  const ProReferralStatus(this.value);
  final String value;

  static ProReferralStatus fromValue(String? raw) {
    final normalized = raw?.trim().toUpperCase() ?? '';
    return ProReferralStatus.values.firstWhere(
      (e) => e.value == normalized,
      orElse: () => ProReferralStatus.unknown,
    );
  }
}

class ProReferralCodeModel {
  const ProReferralCodeModel({
    required this.program,
    required this.code,
    required this.shareText,
  });

  final String program;
  final String code;
  final String shareText;

  factory ProReferralCodeModel.fromJson(Map<String, dynamic> json) {
    final data = _unwrapData(json);
    final code = data['code']?.toString().trim() ?? '';
    final rawShare = data['shareText']?.toString().trim() ?? '';
    return ProReferralCodeModel(
      program: data['program']?.toString() ?? 'PROFESSIONAL_REFERRAL',
      code: code,
      shareText: rawShare.isNotEmpty
          ? rawShare
          : 'Rejoins ImmoPlus avec mon code $code.',
    );
  }
}

class ProReferralValidationResult {
  const ProReferralValidationResult({
    required this.valid,
    this.program,
    this.code,
    this.referrerUserId,
    this.referrerName,
    this.qualification,
    this.reason,
  });

  final bool valid;
  final String? program;
  final String? code;
  final String? referrerUserId;
  final String? referrerName;
  final String? qualification;
  final String? reason;

  String get referrerInitials {
    final name = (referrerName ?? '').trim();
    if (name.isEmpty) return 'PR';
    final parts =
        name.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory ProReferralValidationResult.invalid({String? code, String? reason}) {
    return ProReferralValidationResult(
      valid: false,
      code: code,
      reason: reason,
    );
  }

  factory ProReferralValidationResult.fromJson(Map<String, dynamic> json) {
    final data = _unwrapData(json);
    return ProReferralValidationResult(
      valid: data['valid'] == true,
      program: data['program']?.toString(),
      code: data['code']?.toString().trim(),
      referrerUserId: data['referrerUserId']?.toString(),
      referrerName: data['referrerName']?.toString().trim(),
      qualification: data['qualification']?.toString(),
      reason: data['reason']?.toString(),
    );
  }
}

class ProReferralSteps {
  const ProReferralSteps({
    this.accountCreated = false,
    this.professionalAccountActive = false,
    this.hasValidatedListing = false,
    this.hasFirstPaidReservation = false,
  });

  final bool accountCreated;
  final bool professionalAccountActive;
  final bool hasValidatedListing;
  final bool hasFirstPaidReservation;

  factory ProReferralSteps.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ProReferralSteps();
    return ProReferralSteps(
      accountCreated: json['accountCreated'] == true,
      professionalAccountActive: json['professionalAccountActive'] == true ||
          json['professionalAccountValidated'] == true,
      hasValidatedListing: json['hasValidatedListing'] == true,
      hasFirstPaidReservation: json['hasFirstPaidReservation'] == true,
    );
  }
}

/// Filleul invité par le professionnel connecté (`GET /v2/pro/referrals/me/referrals`).
class ProReferralItem {
  const ProReferralItem({
    required this.relationshipId,
    required this.referredUserId,
    required this.firstName,
    required this.lastName,
    this.companyName,
    this.referredAt,
    required this.code,
    required this.status,
    required this.steps,
    this.accountCreatedAt,
    this.validatedListings = 0,
    this.paidReservations = 0,
    this.firstPaidReservationAt,
    this.rewardStatus,
    this.rewardAmount,
  });

  final String relationshipId;
  final String referredUserId;
  final String firstName;
  final String lastName;
  final String? companyName;
  final DateTime? referredAt;
  final String code;
  final ProReferralStatus status;
  final ProReferralSteps steps;
  final DateTime? accountCreatedAt;
  final int validatedListings;
  final int paidReservations;
  final DateTime? firstPaidReservationAt;
  final String? rewardStatus;
  final int? rewardAmount;

  String get displayName {
    final company = companyName?.trim() ?? '';
    if (company.isNotEmpty) return company;
    final full = '$firstName $lastName'.trim();
    return full.isNotEmpty ? full : 'Professionnel invité';
  }

  String get initials {
    final name = displayName.trim();
    final parts =
        name.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'PR';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  bool get isCredited =>
      status == ProReferralStatus.credited ||
      rewardStatus?.toUpperCase() == 'CREDITED';

  bool get isReversed =>
      status == ProReferralStatus.reversed ||
      rewardStatus?.toUpperCase() == 'REVERSED';

  bool get isQualified => status == ProReferralStatus.qualified || isCredited;

  factory ProReferralItem.fromJson(Map<String, dynamic> json) {
    final rawSteps = json['steps'];
    return ProReferralItem(
      relationshipId: json['relationshipId']?.toString() ?? '',
      referredUserId: json['referredUserId']?.toString() ?? '',
      firstName: json['firstName']?.toString().trim() ?? '',
      lastName: json['lastName']?.toString().trim() ?? '',
      companyName: json['companyName']?.toString().trim(),
      referredAt: _toDate(json['referredAt']),
      code: json['code']?.toString().trim() ?? '',
      status: ProReferralStatus.fromValue(json['status']?.toString()),
      steps: ProReferralSteps.fromJson(
        rawSteps is Map ? Map<String, dynamic>.from(rawSteps) : null,
      ),
      accountCreatedAt: _toDate(json['accountCreatedAt']),
      validatedListings: _toInt(json['validatedListings']),
      paidReservations: _toInt(json['paidReservations']),
      firstPaidReservationAt: _toDate(json['firstPaidReservationAt']),
      rewardStatus: json['rewardStatus']?.toString(),
      rewardAmount: _toNullableInt(json['rewardAmount']),
    );
  }
}

class ProReferralsPageModel {
  const ProReferralsPageModel({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
  });

  final List<ProReferralItem> items;
  final int page;
  final int limit;
  final int total;

  static const ProReferralsPageModel empty = ProReferralsPageModel(
    items: [],
    page: 1,
    limit: 20,
    total: 0,
  );

  factory ProReferralsPageModel.fromJson(Map<String, dynamic> json) {
    final data = _unwrapData(json);
    final rawItems = data['items'];
    final items = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map((e) => ProReferralItem.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const <ProReferralItem>[];
    return ProReferralsPageModel(
      items: items,
      page: _toInt(data['page']) > 0 ? _toInt(data['page']) : 1,
      limit: _toInt(data['limit']) > 0 ? _toInt(data['limit']) : 20,
      total: _toInt(data['total']),
    );
  }
}

/// Statut personnel du professionnel connecté en tant que filleul (`GET /v2/pro/referrals/me/status`).
class ProReferralSelfStatus {
  const ProReferralSelfStatus({
    this.id,
    this.referrerUserId,
    this.referredBy,
    required this.code,
    required this.status,
    required this.steps,
    this.accountCreatedAt,
    this.validatedListings = 0,
    this.paidReservations = 0,
    this.firstPaidReservationAt,
    this.rewardStatus,
    this.rewardAmount,
  });

  final String? id;
  final String? referrerUserId;
  final String? referredBy;
  final String code;
  final ProReferralStatus status;
  final ProReferralSteps steps;
  final DateTime? accountCreatedAt;
  final int validatedListings;
  final int paidReservations;
  final DateTime? firstPaidReservationAt;
  final String? rewardStatus;
  final int? rewardAmount;

  bool get isReferred =>
      referredBy != null &&
      referredBy!.trim().isNotEmpty &&
      status != ProReferralStatus.notReferred;

  ProReferralItem toReferralItem({required String displayName}) {
    return ProReferralItem(
      relationshipId: id ?? '',
      referredUserId: referredBy ?? '',
      firstName: displayName,
      lastName: '',
      companyName: displayName,
      referredAt: accountCreatedAt,
      code: code,
      status: status,
      steps: steps,
      accountCreatedAt: accountCreatedAt,
      validatedListings: validatedListings,
      paidReservations: paidReservations,
      firstPaidReservationAt: firstPaidReservationAt,
      rewardStatus: rewardStatus,
      rewardAmount: rewardAmount,
    );
  }

  factory ProReferralSelfStatus.fromJson(Map<String, dynamic> json) {
    final data = _unwrapData(json);
    final rawSteps = data['steps'];
    return ProReferralSelfStatus(
      id: data['id']?.toString(),
      referrerUserId: data['referrerUserId']?.toString(),
      referredBy: data['referredBy']?.toString(),
      code: data['code']?.toString().trim() ?? '',
      status: ProReferralStatus.fromValue(data['status']?.toString()),
      steps: ProReferralSteps.fromJson(
        rawSteps is Map ? Map<String, dynamic>.from(rawSteps) : null,
      ),
      accountCreatedAt: _toDate(data['accountCreatedAt']),
      validatedListings: _toInt(data['validatedListings']),
      paidReservations: _toInt(data['paidReservations']),
      firstPaidReservationAt: _toDate(data['firstPaidReservationAt']),
      rewardStatus: data['rewardStatus']?.toString(),
      rewardAmount: _toNullableInt(data['rewardAmount']),
    );
  }
}

class ProReferralRewardItem {
  const ProReferralRewardItem({
    required this.referredUserId,
    required this.reservationId,
    required this.amount,
    required this.status,
    this.createdAt,
  });

  final String referredUserId;
  final String reservationId;
  final int amount;
  final String status;
  final DateTime? createdAt;

  factory ProReferralRewardItem.fromJson(Map<String, dynamic> json) {
    return ProReferralRewardItem(
      referredUserId: json['referredUserId']?.toString() ?? '',
      reservationId: json['reservationId']?.toString() ?? '',
      amount: _toInt(json['amount']),
      status: json['status']?.toString() ?? '',
      createdAt: _toDate(json['createdAt']),
    );
  }
}

class ProReferralRewardsModel {
  const ProReferralRewardsModel({
    required this.balance,
    required this.currency,
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
  });

  final int balance;
  final String currency;
  final List<ProReferralRewardItem> items;
  final int page;
  final int limit;
  final int total;

  static const ProReferralRewardsModel empty = ProReferralRewardsModel(
    balance: 0,
    currency: 'XOF',
    items: [],
    page: 1,
    limit: 20,
    total: 0,
  );

  factory ProReferralRewardsModel.fromJson(Map<String, dynamic> json) {
    final data = _unwrapData(json);
    final rawItems = data['items'];
    final items = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map((e) =>
                ProReferralRewardItem.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const <ProReferralRewardItem>[];

    return ProReferralRewardsModel(
      balance: _toInt(data['balance']),
      currency: data['currency']?.toString() ?? 'XOF',
      items: items,
      page: _toInt(data['page']) > 0 ? _toInt(data['page']) : 1,
      limit: _toInt(data['limit']) > 0 ? _toInt(data['limit']) : 20,
      total: _toInt(data['total']),
    );
  }
}
