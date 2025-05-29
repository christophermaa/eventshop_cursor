/// Event categories available in the platform.
/// Corresponds to the PostgreSQL ENUM type `event_category_enum`.
enum EventCategoryEnum {
  trip,
  concert,
  workshop,
  conference,
  studentEvent,
  generalEvent,
  onlineEvent,
  sports,
  community;

  static EventCategoryEnum? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'trip': return EventCategoryEnum.trip;
      case 'concert': return EventCategoryEnum.concert;
      case 'workshop': return EventCategoryEnum.workshop;
      case 'conference': return EventCategoryEnum.conference;
      case 'student_event': return EventCategoryEnum.studentEvent;
      case 'general_event': return EventCategoryEnum.generalEvent;
      case 'online_event': return EventCategoryEnum.onlineEvent;
      case 'sports': return EventCategoryEnum.sports;
      case 'community': return EventCategoryEnum.community;
      default: return null;
    }
  }

  String toJson() {
    switch (this) {
      case EventCategoryEnum.studentEvent: return 'student_event';
      case EventCategoryEnum.generalEvent: return 'general_event';
      case EventCategoryEnum.onlineEvent: return 'online_event';
      default: return name;
    }
  }
}
