import 'package:intl/intl.dart';
import 'package:json_annotation/json_annotation.dart';

/// Custom JsonConverter for Supabase 'time' type (HH:mm:ss)
class SupabaseTimeConverter implements JsonConverter<DateTime?, String?> {
  const SupabaseTimeConverter();

  @override
  DateTime? fromJson(String? jsonValue) {
    if (jsonValue == null || jsonValue.isEmpty) {
      return null;
    }
    try {
      final parts = jsonValue.split(':');
      if (parts.length < 2) { // Expect at least HH:mm
        print('Warning: Invalid time string format for SupabaseTimeConverter: $jsonValue');
        return null; 
      }
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      // Handle potential fractional seconds from DB by splitting on '.' if present
      final second = parts.length > 2 ? int.parse(parts[2].split('.')[0]) : 0;

      // Use a fixed date (Unix epoch in UTC) for consistency with time-only values
      return DateTime.utc(1970, 1, 1, hour, minute, second);
    } catch (e) {
      print('Error converting time string "$jsonValue" to DateTime: $e');
      return null; // Or handle error as appropriate
    }
  }

  @override
  String? toJson(DateTime? dateTime) {
    if (dateTime == null) {
      return null;
    }
    // Format as HH:mm:ss. Ensure UTC if the DateTime object might be local.
    // If the DateTime from fromJson is always UTC, then .toUtc() here is for safety.
    return DateFormat('HH:mm:ss').format(dateTime.toUtc());
  }
}
