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
}

extension EventCategoryEnumDisplay on EventCategoryEnum {
  String get displayName {
    switch (this) {
      case EventCategoryEnum.trip:
        return 'Trip';
      case EventCategoryEnum.concert:
        return 'Concert';
      case EventCategoryEnum.workshop:
        return 'Workshop';
      case EventCategoryEnum.conference:
        return 'Conference';
      case EventCategoryEnum.studentEvent:
        return 'Student Event';
      case EventCategoryEnum.generalEvent:
        return 'General Event';
      case EventCategoryEnum.onlineEvent:
        return 'Online Event';
      case EventCategoryEnum.sports:
        return 'Sports';
      case EventCategoryEnum.community:
        return 'Community';
    }
  }

  String toJson() {
    switch (this) {
      case EventCategoryEnum.trip:
        return 'trip';
      case EventCategoryEnum.concert:
        return 'concert';
      case EventCategoryEnum.workshop:
        return 'workshop';
      case EventCategoryEnum.conference:
        return 'conference';
      case EventCategoryEnum.studentEvent:
        return 'student_event';
      case EventCategoryEnum.generalEvent:
        return 'general_event';
      case EventCategoryEnum.onlineEvent:
        return 'online_event';
      case EventCategoryEnum.sports:
        return 'sports';
      case EventCategoryEnum.community:
        return 'community';
    }
  }
}

EventCategoryEnum eventCategoryEnumFromString(String? value) {
  if (value == null || value.trim().isEmpty) return EventCategoryEnum.generalEvent;
  final normalized = value.trim().toLowerCase().replaceAll('-', '_');
  switch (normalized) {
    case 'trip':
      return EventCategoryEnum.trip;
    case 'concert':
      return EventCategoryEnum.concert;
    case 'workshop':
      return EventCategoryEnum.workshop;
    case 'conference':
      return EventCategoryEnum.conference;
    case 'student_event':
    case 'studentevent':
    case 'student':
      return EventCategoryEnum.studentEvent;
    case 'general_event':
    case 'generalevent':
    case 'general':
      return EventCategoryEnum.generalEvent;
    case 'online_event':
    case 'onlineevent':
    case 'online':
      return EventCategoryEnum.onlineEvent;
    case 'sports':
      return EventCategoryEnum.sports;
    case 'community':
      return EventCategoryEnum.community;
    default:
      return EventCategoryEnum.generalEvent; // fallback
  }
}

