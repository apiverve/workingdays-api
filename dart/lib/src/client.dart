import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

/// Validation rule for a parameter.
class ValidationRule {
  final String type;
  final bool required;
  final num? min;
  final num? max;
  final int? minLength;
  final int? maxLength;
  final String? format;
  final List<String>? enumValues;

  const ValidationRule({
    required this.type,
    required this.required,
    this.min,
    this.max,
    this.minLength,
    this.maxLength,
    this.format,
    this.enumValues,
  });
}

/// Exception thrown when parameter validation fails.
class WorkingdaysValidationException implements Exception {
  final List<String> errors;

  WorkingdaysValidationException(this.errors);

  @override
  String toString() => 'WorkingdaysValidationException: ${errors.join("; ")}';
}

/// Format validation patterns.
final _formatPatterns = {
  'email': RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$'),
  'url': RegExp(r'^https?://.+'),
  'ip': RegExp(r'^(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$|^([0-9a-fA-F]{1,4}:){7}[0-9a-fA-F]{1,4}$'),
  'date': RegExp(r'^\d{4}-\d{2}-\d{2}$'),
  'hexColor': RegExp(r'^#?([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$'),
};

/// Working Days API client.
///
/// For more information, visit: https://apiverve.com/marketplace/workingdays?utm_source=dart&utm_medium=referral&utm_content=readme
///
/// Parameters:
/// * [country] (required) - The 2-letter country code you want to get the number of working days for (UK is accepted for GB) [minLength: 2, maxLength: 2]
/// * [month] - The month you want to get the number of working days for [min: 1, max: 12]
/// * [year] - The year you want to get the number of working days for; defaults to the current year [min: 2000, max: 2050]
/// * [region] - Optional state or region code within the country for regional public holidays (e.g. CA for California, BY for Bavaria) [maxLength: 5]
/// * [weekend] - Comma-separated weekend days as names or numbers 0-6 (Sunday=0), or none. Defaults to the country's weekend (fri,sat for SA, IL, EG and other Gulf/MENA countries; fri for IR; sat,sun elsewhere) [maxLength: 60]
/// * [start] - Start date (YYYY-MM-DD). With end, counts working days across that range (up to 366 days, inclusive) instead of a month. With addDays, the date to count from (defaults to today) [format: date]
/// * [end] - End date (YYYY-MM-DD), inclusive. Used with start [format: date]
/// * [addDays] - Number of working days to add to start (negative to subtract). The start date itself is not counted. Returns resultDate plus the days it stepped over [min: -250, max: 250, format: date]
class WorkingdaysClient {
  final String apiKey;
  final String baseUrl;
  final http.Client _httpClient;

  /// Validation rules for parameters.
  static final Map<String, ValidationRule> _validationRules = <String, ValidationRule>{
    'country': ValidationRule(type: 'string', required: true, minLength: 2, maxLength: 2),
    'month': ValidationRule(type: 'integer', required: false, min: 1, max: 12),
    'year': ValidationRule(type: 'integer', required: false, min: 2000, max: 2050),
    'region': ValidationRule(type: 'string', required: false, maxLength: 5),
    'weekend': ValidationRule(type: 'string', required: false, maxLength: 60),
    'start': ValidationRule(type: 'string', required: false, format: 'date'),
    'end': ValidationRule(type: 'string', required: false, format: 'date'),
    'addDays': ValidationRule(type: 'integer', required: false, min: -250, max: 250, format: 'date'),
  };

  WorkingdaysClient(this.apiKey, {
    this.baseUrl = 'https://api.apiverve.com/v1/workingdays',
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  /// Validates parameters against defined rules.
  /// Throws [WorkingdaysValidationException] if validation fails.
  void _validateParams(Map<String, dynamic> params) {
    final errors = <String>[];

    for (final entry in _validationRules.entries) {
      final paramName = entry.key;
      final rule = entry.value;
      final value = params[paramName];

      // Check required
      if (rule.required && (value == null || (value is String && value.isEmpty))) {
        errors.add('Required parameter [$paramName] is missing');
        continue;
      }

      if (value == null) continue;

      // Type-specific validation
      if (rule.type == 'integer' || rule.type == 'number') {
        final numValue = value is num ? value : num.tryParse(value.toString());
        if (numValue == null) {
          errors.add('Parameter [$paramName] must be a valid ${rule.type}');
          continue;
        }
        if (rule.min != null && numValue < rule.min!) {
          errors.add('Parameter [$paramName] must be at least ${rule.min}');
        }
        if (rule.max != null && numValue > rule.max!) {
          errors.add('Parameter [$paramName] must be at most ${rule.max}');
        }
      } else if (rule.type == 'string' && value is String) {
        if (rule.minLength != null && value.length < rule.minLength!) {
          errors.add('Parameter [$paramName] must be at least ${rule.minLength} characters');
        }
        if (rule.maxLength != null && value.length > rule.maxLength!) {
          errors.add('Parameter [$paramName] must be at most ${rule.maxLength} characters');
        }
        if (rule.format != null && _formatPatterns.containsKey(rule.format)) {
          if (!_formatPatterns[rule.format]!.hasMatch(value)) {
            errors.add('Parameter [$paramName] must be a valid ${rule.format}');
          }
        }
      }

      // Enum validation
      if (rule.enumValues != null && rule.enumValues!.isNotEmpty) {
        if (!rule.enumValues!.contains(value.toString())) {
          errors.add('Parameter [$paramName] must be one of: ${rule.enumValues!.join(", ")}');
        }
      }
    }

    if (errors.isNotEmpty) {
      throw WorkingdaysValidationException(errors);
    }
  }

  /// Execute a request to the Working Days API.
  ///
  /// Parameters are validated before sending the request.
  Future<WorkingdaysResponse> execute(Map<String, dynamic> params) async {
    // Validate parameters
    _validateParams(params);
    if (apiKey.isEmpty) {
      throw WorkingdaysException('API key is required. Get your API key at: https://apiverve.com');
    }

    try {
      final uri = Uri.parse(baseUrl).replace(
        queryParameters: params.map((key, value) => MapEntry(key, value.toString())),
      );

      final response = await _httpClient.get(
        uri,
        headers: {
          'x-api-key': apiKey,
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return WorkingdaysResponse.fromJson(json);
      } else if (response.statusCode == 401) {
        throw WorkingdaysException('Invalid API key');
      } else if (response.statusCode == 404) {
        throw WorkingdaysException('Resource not found');
      } else {
        throw WorkingdaysException('API error: ${response.statusCode}');
      }
    } catch (e) {
      if (e is WorkingdaysException) rethrow;
      throw WorkingdaysException('Request failed: $e');
    }
  }


  /// Close the HTTP client.
  void close() {
    _httpClient.close();
  }
}

/// Exception thrown by the Working Days API client.
class WorkingdaysException implements Exception {
  final String message;

  WorkingdaysException(this.message);

  @override
  String toString() => 'WorkingdaysException: $message';
}
