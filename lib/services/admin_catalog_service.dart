import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ai_astrologer.dart';

class AstrologyFacility {
  final String id;
  final String name;
  final String description;
  final int priceInr;
  final String billingUnit;
  final bool enabled;

  const AstrologyFacility({
    required this.id,
    required this.name,
    required this.description,
    required this.priceInr,
    required this.billingUnit,
    required this.enabled,
  });

  AstrologyFacility copyWith({
    String? name,
    String? description,
    int? priceInr,
    String? billingUnit,
    bool? enabled,
  }) {
    return AstrologyFacility(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      priceInr: priceInr ?? this.priceInr,
      billingUnit: billingUnit ?? this.billingUnit,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, Object> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'priceInr': priceInr,
        'billingUnit': billingUnit,
        'enabled': enabled,
      };

  factory AstrologyFacility.fromJson(Map<String, dynamic> json) {
    return AstrologyFacility(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      priceInr: json['priceInr'] as int,
      billingUnit: json['billingUnit'] as String,
      enabled: json['enabled'] as bool,
    );
  }
}

class FounderPayoutProfile {
  final String provider;
  final String beneficiaryName;
  final String merchantReference;
  final String destinationLast4;

  // Razorpay settings
  final String razorpayKeyId;
  final String razorpayKeySecret;
  final String razorpayUpiId;
  final String razorpayBankAccountName;
  final String razorpayBankAccountNumber;
  final String razorpayBankIfsc;
  final String razorpayBankAccountType;

  const FounderPayoutProfile({
    required this.provider,
    required this.beneficiaryName,
    required this.merchantReference,
    required this.destinationLast4,
    this.razorpayKeyId = '',
    this.razorpayKeySecret = '',
    this.razorpayUpiId = '',
    this.razorpayBankAccountName = '',
    this.razorpayBankAccountNumber = '',
    this.razorpayBankIfsc = '',
    this.razorpayBankAccountType = 'savings',
  });

  Map<String, String> toJson() => {
        'provider': provider,
        'beneficiaryName': beneficiaryName,
        'merchantReference': merchantReference,
        'destinationLast4': destinationLast4,
        'razorpayKeyId': razorpayKeyId,
        'razorpayKeySecret': razorpayKeySecret,
        'razorpayUpiId': razorpayUpiId,
        'razorpayBankAccountName': razorpayBankAccountName,
        'razorpayBankAccountNumber': razorpayBankAccountNumber,
        'razorpayBankIfsc': razorpayBankIfsc,
        'razorpayBankAccountType': razorpayBankAccountType,
      };

  factory FounderPayoutProfile.fromJson(Map<String, dynamic> json) =>
      FounderPayoutProfile(
        provider: json['provider'] as String,
        beneficiaryName: json['beneficiaryName'] as String,
        merchantReference: json['merchantReference'] as String,
        destinationLast4: json['destinationLast4'] as String,
        razorpayKeyId: json['razorpayKeyId'] as String? ?? '',
        razorpayKeySecret: json['razorpayKeySecret'] as String? ?? '',
        razorpayUpiId: json['razorpayUpiId'] as String? ?? '',
        razorpayBankAccountName:
            json['razorpayBankAccountName'] as String? ?? '',
        razorpayBankAccountNumber:
            json['razorpayBankAccountNumber'] as String? ?? '',
        razorpayBankIfsc: json['razorpayBankIfsc'] as String? ?? '',
        razorpayBankAccountType:
            json['razorpayBankAccountType'] as String? ?? 'savings',
      );
}

class AdminCatalogService extends ChangeNotifier {
  AdminCatalogService._();

  static final instance = AdminCatalogService._();

  static const _facilitiesKey = 'myastro.admin.facilities.v1';
  static const _aiRatesKey = 'myastro.admin.aiRates.v1';
  static const _payoutProfileKey = 'myastro.admin.payoutProfile.v1';

  static const _defaultFacilities = <AstrologyFacility>[
    AstrologyFacility(
        id: 'kundli',
        name: 'Free Kundli',
        description: 'Birth chart and basic planetary placements',
        priceInr: 0,
        billingUnit: 'Free',
        enabled: true),
    AstrologyFacility(
        id: 'matching',
        name: 'Kundli matching',
        description: 'Guna milan and compatibility overview',
        priceInr: 149,
        billingUnit: 'per report',
        enabled: true),
    AstrologyFacility(
        id: 'horoscope',
        name: 'Daily horoscope',
        description: 'Daily zodiac readings and outlook',
        priceInr: 0,
        billingUnit: 'Free',
        enabled: true),
    AstrologyFacility(
        id: 'panchang',
        name: 'Panchang calendar',
        description: 'Tithi, nakshatra, muhurat and festivals',
        priceInr: 0,
        billingUnit: 'Free',
        enabled: true),
    AstrologyFacility(
        id: 'ai-chat',
        name: 'AI astrologer chat',
        description: 'Personalized AI guide sessions, billed by active minute',
        priceInr: 19,
        billingUnit: 'per minute',
        enabled: true),
    AstrologyFacility(
        id: 'human-chat',
        name: 'Astrologer chat',
        description: 'One-to-one consultation with a human astrologer',
        priceInr: 25,
        billingUnit: 'per minute',
        enabled: true),
    AstrologyFacility(
        id: 'voice-call',
        name: 'Astrologer voice call',
        description: 'Private audio consultation',
        priceInr: 35,
        billingUnit: 'per minute',
        enabled: true),
    AstrologyFacility(
        id: 'video-call',
        name: 'Astrologer video call',
        description: 'Private video consultation',
        priceInr: 65,
        billingUnit: 'per minute',
        enabled: true),
    AstrologyFacility(
        id: 'life-report',
        name: 'Personal life report',
        description: 'Detailed written birth-chart report',
        priceInr: 299,
        billingUnit: 'per report',
        enabled: true),
  ];

  late List<AstrologyFacility> _facilities = List.of(_defaultFacilities);
  Map<String, int> _aiRates = {
    for (final astrologer in aiAstrologers)
      astrologer.id: astrologer.pricePerMinute,
  };
  FounderPayoutProfile _payoutProfile = const FounderPayoutProfile(
    provider: 'Not connected',
    beneficiaryName: 'Founder account',
    merchantReference: 'Not configured',
    destinationLast4: '',
    razorpayKeyId: '',
    razorpayKeySecret: '',
    razorpayUpiId: '',
    razorpayBankAccountName: '',
    razorpayBankAccountNumber: '',
    razorpayBankIfsc: '',
    razorpayBankAccountType: 'savings',
  );
  SharedPreferences? _preferences;

  List<AstrologyFacility> get facilities => List.unmodifiable(_facilities);
  FounderPayoutProfile get payoutProfile => _payoutProfile;

  int aiRateFor(String id) =>
      _aiRates[id] ??
      aiAstrologers.firstWhere((guide) => guide.id == id).pricePerMinute;

  Future<void> load() async {
    _preferences = await SharedPreferences.getInstance();
    final facilitiesJson = _preferences?.getString(_facilitiesKey);
    final ratesJson = _preferences?.getString(_aiRatesKey);
    final payoutJson = _preferences?.getString(_payoutProfileKey);
    if (facilitiesJson != null) {
      final decoded = jsonDecode(facilitiesJson) as List<dynamic>;
      _facilities = decoded
          .map((entry) =>
              AstrologyFacility.fromJson(entry as Map<String, dynamic>))
          .toList();
    }
    if (ratesJson != null) {
      final decoded = jsonDecode(ratesJson) as Map<String, dynamic>;
      _aiRates = decoded.map((key, value) => MapEntry(key, value as int));
    }
    if (payoutJson != null) {
      _payoutProfile = FounderPayoutProfile.fromJson(
        jsonDecode(payoutJson) as Map<String, dynamic>,
      );
    }
    notifyListeners();
  }

  Future<void> updateFacility(AstrologyFacility facility) async {
    final index = _facilities.indexWhere((item) => item.id == facility.id);
    if (index < 0) return;
    _facilities[index] = facility;
    notifyListeners();
    await _saveFacilities();
  }

  Future<void> updateAiRate(String id, int priceInr) async {
    _aiRates = {..._aiRates, id: priceInr};
    notifyListeners();
    final preferences = _preferences ??= await SharedPreferences.getInstance();
    await preferences.setString(_aiRatesKey, jsonEncode(_aiRates));
  }

  Future<void> updatePayoutProfile(FounderPayoutProfile profile) async {
    _payoutProfile = profile;
    notifyListeners();
    final preferences = _preferences ??= await SharedPreferences.getInstance();
    await preferences.setString(
        _payoutProfileKey, jsonEncode(profile.toJson()));
  }

  Future<void> _saveFacilities() async {
    final preferences = _preferences ??= await SharedPreferences.getInstance();
    await preferences.setString(
      _facilitiesKey,
      jsonEncode(_facilities.map((item) => item.toJson()).toList()),
    );
  }
}
