/// Response models for the Working Days API.

/// API Response wrapper.
class WorkingdaysResponse {
  final String status;
  final dynamic error;
  final WorkingdaysData? data;

  /// Set only when the current plan locks one or more fields; null otherwise.
  final PremiumInfo? premium;

  WorkingdaysResponse({
    required this.status,
    this.error,
    this.data,
    this.premium,
  });

  factory WorkingdaysResponse.fromJson(Map<String, dynamic> json) => WorkingdaysResponse(
    status: json['status'] as String? ?? '',
    error: json['error'],
    data: json['data'] != null ? WorkingdaysData.fromJson(json['data']) : null,
    premium: json['premium'] != null ? PremiumInfo.fromJson(json['premium']) : null,
  );

  Map<String, dynamic> toJson() => {
    'status': status,
    if (error != null) 'error': error,
    if (data != null) 'data': data,
    if (premium != null) 'premium': premium!.toJson(),
  };
}

/// Describes fields the current plan does not unlock. Locked fields arrive as null
/// in [data], and [lockedFields] names them (nested ones use dot paths).
class PremiumInfo {
  final String? message;
  final String? upgradeUrl;
  final List<String>? lockedFields;

  PremiumInfo({this.message, this.upgradeUrl, this.lockedFields});

  factory PremiumInfo.fromJson(Map<String, dynamic> json) => PremiumInfo(
    message: json['message'] as String?,
    upgradeUrl: json['upgrade_url'] as String?,
    lockedFields: (json['locked_fields'] as List?)?.map((e) => e.toString()).toList(),
  );

  Map<String, dynamic> toJson() => {
    if (message != null) 'message': message,
    if (upgradeUrl != null) 'upgrade_url': upgradeUrl,
    if (lockedFields != null) 'locked_fields': lockedFields,
  };
}

/// Response data for the Working Days API.

class WorkingdaysData {
  num? workingDaysCount;
  num? nonWorkingDaysCount;
  List<String>? workingDays;
  List<WorkingdaysDataNonworkingdaysItem>? nonWorkingDays;
  List<String>? weekendDays;

  WorkingdaysData({
    this.workingDaysCount,
    this.nonWorkingDaysCount,
    this.workingDays,
    this.nonWorkingDays,
    this.weekendDays,
  });

  factory WorkingdaysData.fromJson(Map<String, dynamic> json) => WorkingdaysData(
      workingDaysCount: json['workingDaysCount'],
      nonWorkingDaysCount: json['nonWorkingDaysCount'],
      workingDays: (json['workingDays'] as List?)?.cast<String>(),
      nonWorkingDays: (json['nonWorkingDays'] as List?)?.map((e) => WorkingdaysDataNonworkingdaysItem.fromJson(e)).toList(),
      weekendDays: (json['weekendDays'] as List?)?.cast<String>(),
    );
}

class WorkingdaysDataNonworkingdaysItem {
  String? date;
  List<String>? reasons;
  dynamic holidayName;
  dynamic holidayNameEn;

  WorkingdaysDataNonworkingdaysItem({
    this.date,
    this.reasons,
    this.holidayName,
    this.holidayNameEn,
  });

  factory WorkingdaysDataNonworkingdaysItem.fromJson(Map<String, dynamic> json) => WorkingdaysDataNonworkingdaysItem(
      date: json['date'],
      reasons: (json['reasons'] as List?)?.cast<String>(),
      holidayName: json['holiday_name'],
      holidayNameEn: json['holiday_name_en'],
    );
}

class WorkingdaysRequest {
  String country;
  int? month;
  int? year;
  String? region;
  String? weekend;
  String? start;
  String? end;
  int? addDays;

  WorkingdaysRequest({
    required this.country,
    this.month,
    this.year,
    this.region,
    this.weekend,
    this.start,
    this.end,
    this.addDays,
  });

  Map<String, dynamic> toJson() => {
      'country': country,
      if (month != null) 'month': month,
      if (year != null) 'year': year,
      if (region != null) 'region': region,
      if (weekend != null) 'weekend': weekend,
      if (start != null) 'start': start,
      if (end != null) 'end': end,
      if (addDays != null) 'addDays': addDays,
    };
}
