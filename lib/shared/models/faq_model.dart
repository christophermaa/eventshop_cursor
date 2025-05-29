/// FAQ model for event-related frequently asked questions.
/// Used for fetching and displaying FAQs from Supabase.
import 'package:equatable/equatable.dart';

/// Represents a single FAQ entry for an event.
class FaqModel extends Equatable {
  /// Unique identifier for the FAQ.
  final String id;

  /// The event ID this FAQ belongs to.
  final String eventId;

  /// The question text.
  final String question;

  /// The answer in HTML (safe for rendering with flutter_html).
  final String answerHtml;

  /// Optional sort order for display.
  final int? sortOrder;

  const FaqModel({
    required this.id,
    required this.eventId,
    required this.question,
    required this.answerHtml,
    this.sortOrder,
  });

  /// Create a FaqModel from a Supabase row (map).
  factory FaqModel.fromMap(Map<String, dynamic> map) {
    return FaqModel(
      id: map['id'] as String,
      eventId: map['event_id'] as String,
      question: map['question'] as String,
      answerHtml: map['answer_html'] as String,
      sortOrder: map['sort_order'] as int?,
    );
  }

  /// Convert this model to a map (for inserts/updates).
  Map<String, dynamic> toMap() => {
        'id': id,
        'event_id': eventId,
        'question': question,
        'answer_html': answerHtml,
        'sort_order': sortOrder,
      };

  @override
  List<Object?> get props => [id, eventId, question, answerHtml, sortOrder];
}
