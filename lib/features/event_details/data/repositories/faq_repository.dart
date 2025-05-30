import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:eventshop_cursor/core/error_handling/app_exception.dart';
import 'package:eventshop_cursor/shared/models/faq_model.dart';

/// Abstract repository for fetching FAQ data.
abstract class FaqRepository {
  /// Fetches FAQs for a specific event by its ID.
  Future<List<FaqModel>> getFaqsForEvent(String eventId);
}

/// Implementation of [FaqRepository] using Supabase.
class FaqRepositoryImpl implements FaqRepository {
  final SupabaseClient supabaseClient;

  FaqRepositoryImpl({required this.supabaseClient});

  @override
  Future<List<FaqModel>> getFaqsForEvent(String eventId) async {
    try {
      final response = await supabaseClient
          .from('event_faqs')
          .select()
          .eq('event_id', eventId)
          .order('sort_order', ascending: true);

      final data = response as List<dynamic>? ?? []; 
      return data.map((item) => FaqModel.fromMap(item as Map<String, dynamic>)).toList();
    } catch (e, stackTrace) { 
      if (e is PostgrestException) {
         throw UnexpectedException('Failed to fetch FAQs from database: ${e.message}', stackTrace);
      }
      throw UnexpectedException(
        'An unexpected error occurred while loading FAQs for event $eventId: ${e.toString()}',
        stackTrace,
      );
    }
  }
}
