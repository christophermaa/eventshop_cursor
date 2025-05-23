import 'package:flutter/foundation.dart' show immutable;

/// Defines the role of a member within an organization.
/// Corresponds to the PostgreSQL ENUM type `organization_role`.
@immutable
enum OrganizationRole {
  owner,
  admin,
  editor,
  viewer,
  finance;

  /// Creates an [OrganizationRole] from a string value.
  ///
  /// Returns `null` if the string does not match any known role.
  /// This is useful for gracefully handling unexpected values from the database.
  static OrganizationRole? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'owner':
        return OrganizationRole.owner;
      case 'admin':
        return OrganizationRole.admin;
      case 'editor':
        return OrganizationRole.editor;
      case 'viewer':
        return OrganizationRole.viewer;
      case 'finance':
        return OrganizationRole.finance;
      default:
        // Optionally log an unknown value
        // print('Unknown OrganizationRole: \$value');
        return null; // Or throw an error, or return a default
    }
  }

  /// Converts the enum to its string representation for database storage.
  String toJson() => name;
}

/// Defines the various statuses an entity can have across the platform.
/// Corresponds to the PostgreSQL ENUM type `entity_status`.
@immutable
enum EntityStatus {
  draft,
  pendingApproval,
  pending,
  locked,
  approved,
  rejected,
  pendingInvitation,
  active,
  inactive,
  privatePublished,
  published,
  unlisted,
  canceled,
  completed,
  archived,
  voided,
  checkedIn,
  transferred,
  trialing,
  pastDue,
  unpaid,
  incomplete,
  pendingPayment,
  awaitingConfirmation,
  processing,
  paid,
  failed,
  partiallyRefunded,
  refunded,
  waiting,
  notifiedAvailable,
  bookedFromWaitlist,
  expiredNotification,
  canceledByUser;

  /// Creates an [EntityStatus] from a string value.
  ///
  /// Handles PostgreSQL enum values like 'pending_approval' by mapping
  /// them to the appropriate camelCase Dart enum member.
  /// Returns `null` if the string does not match any known status.
  static EntityStatus? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'draft':
        return EntityStatus.draft;
      case 'pending_approval':
        return EntityStatus.pendingApproval;
      case 'pending':
        return EntityStatus.pending;
      case 'locked':
        return EntityStatus.locked;
      case 'approved':
        return EntityStatus.approved;
      case 'rejected':
        return EntityStatus.rejected;
      case 'pending_invitation':
        return EntityStatus.pendingInvitation;
      case 'active':
        return EntityStatus.active;
      case 'inactive':
        return EntityStatus.inactive;
      case 'private_published':
        return EntityStatus.privatePublished;
      case 'published':
        return EntityStatus.published;
      case 'unlisted':
        return EntityStatus.unlisted;
      case 'canceled':
        return EntityStatus.canceled;
      case 'completed':
        return EntityStatus.completed;
      case 'archived':
        return EntityStatus.archived;
      case 'voided':
        return EntityStatus.voided;
      case 'checked_in':
        return EntityStatus.checkedIn;
      case 'transferred':
        return EntityStatus.transferred;
      case 'trialing':
        return EntityStatus.trialing;
      case 'past_due':
        return EntityStatus.pastDue;
      case 'unpaid':
        return EntityStatus.unpaid;
      case 'incomplete':
        return EntityStatus.incomplete;
      case 'pending_payment':
        return EntityStatus.pendingPayment;
      case 'awaiting_confirmation':
        return EntityStatus.awaitingConfirmation;
      case 'processing':
        return EntityStatus.processing;
      case 'paid':
        return EntityStatus.paid;
      case 'failed':
        return EntityStatus.failed;
      case 'partially_refunded':
        return EntityStatus.partiallyRefunded;
      case 'refunded':
        return EntityStatus.refunded;
      case 'waiting':
        return EntityStatus.waiting;
      case 'notified_available':
        return EntityStatus.notifiedAvailable;
      case 'booked_from_waitlist':
        return EntityStatus.bookedFromWaitlist;
      case 'expired_notification':
        return EntityStatus.expiredNotification;
      case 'canceled_by_user':
        return EntityStatus.canceledByUser;
      default:
        // print('Unknown EntityStatus: \$value');
        return null;
    }
  }

  /// Converts the enum to its string representation for database storage.
  /// Handles cases like `pendingApproval` by converting to `pending_approval`.
  String toJson() {
    // Convert camelCase to snake_case for DB consistency
    return name.replaceAllMapped(RegExp(r'(?<=[a-z])([A-Z])'),
        (Match m) => '_${m.group(1)}').toLowerCase();
  }
}

/// Defines the visibility status for entities like events.
/// Corresponds to the PostgreSQL ENUM type `visibility_enum`.
@immutable
enum VisibilityType {
  public,
  unlisted,
  privateInviteOnly;

  static VisibilityType? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'public':
        return VisibilityType.public;
      case 'unlisted':
        return VisibilityType.unlisted;
      case 'private_invite_only':
        return VisibilityType.privateInviteOnly;
      default:
        // print('Unknown VisibilityType: \$value');
        return null;
    }
  }

  String toJson() {
     if (this == VisibilityType.privateInviteOnly) {
      return 'private_invite_only';
    }
    return name;
  }
}

/// Defines the types for itinerary items within a trip or event schedule.
/// Corresponds to the PostgreSQL ENUM type `itinerary_item_type_enum`.
@immutable
enum ItineraryItemType {
  activity,
  meal,
  transfer,
  accommodationCheckInOut,
  flight,
  trainJourney,
  boatTrip,
  guidedTourSlot,
  workshopSession,
  freeTimeSlot,
  briefingSession,
  debriefingSession,
  customPointOfInterest,
  transitConnection,
  other;

  static ItineraryItemType? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'activity':
        return ItineraryItemType.activity;
      case 'meal':
        return ItineraryItemType.meal;
      case 'transfer':
        return ItineraryItemType.transfer;
      case 'accommodation_check_in_out':
        return ItineraryItemType.accommodationCheckInOut;
      case 'flight':
        return ItineraryItemType.flight;
      case 'train_journey':
        return ItineraryItemType.trainJourney;
      case 'boat_trip':
        return ItineraryItemType.boatTrip;
      case 'guided_tour_slot':
        return ItineraryItemType.guidedTourSlot;
      case 'workshop_session':
        return ItineraryItemType.workshopSession;
      case 'free_time_slot':
        return ItineraryItemType.freeTimeSlot;
      case 'briefing_session':
        return ItineraryItemType.briefingSession;
      case 'debriefing_session':
        return ItineraryItemType.debriefingSession;
      case 'custom_point_of_interest':
        return ItineraryItemType.customPointOfInterest;
      case 'transit_connection':
        return ItineraryItemType.transitConnection;
      case 'other':
        return ItineraryItemType.other;
      default:
        // print('Unknown ItineraryItemType: \$value');
        return null;
    }
  }

  String toJson() {
    if (this == ItineraryItemType.accommodationCheckInOut) return 'accommodation_check_in_out';
    if (this == ItineraryItemType.trainJourney) return 'train_journey';
    if (this == ItineraryItemType.boatTrip) return 'boat_trip';
    if (this == ItineraryItemType.guidedTourSlot) return 'guided_tour_slot';
    if (this == ItineraryItemType.workshopSession) return 'workshop_session';
    if (this == ItineraryItemType.freeTimeSlot) return 'free_time_slot';
    if (this == ItineraryItemType.briefingSession) return 'briefing_session';
    if (this == ItineraryItemType.debriefingSession) return 'debriefing_session';
    if (this == ItineraryItemType.customPointOfInterest) return 'custom_point_of_interest';
    if (this == ItineraryItemType.transitConnection) return 'transit_connection';
    return name;
  }
}

/// Defines the types of products or services offered.
/// Corresponds to the PostgreSQL ENUM type `product_type_enum`.
@immutable
enum ProductType {
  ticketBase,
  ticketTier,
  addonEventService,
  addonActivity,
  addonFoodBeverage,
  addonMerchandise,
  accommodationRoomType,
  merchandiseOrg, // Added from schema-enums
  other;

  static ProductType? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'ticket_base':
        return ProductType.ticketBase;
      case 'ticket_tier':
        return ProductType.ticketTier;
      case 'addon_event_service':
        return ProductType.addonEventService;
      case 'addon_activity':
        return ProductType.addonActivity;
      case 'addon_food_beverage':
        return ProductType.addonFoodBeverage;
      case 'addon_merchandise':
        return ProductType.addonMerchandise;
      case 'accommodation_room_type':
        return ProductType.accommodationRoomType;
      case 'merchandise_org':
        return ProductType.merchandiseOrg;
      case 'other':
        return ProductType.other;
      default:
        // print('Unknown ProductType: \$value');
        return null;
    }
  }

   String toJson() {
    // Convert camelCase to snake_case for DB consistency
    return name.replaceAllMapped(RegExp(r'(?<=[a-z])([A-Z])'),
        (Match m) => '_${m.group(1)}').toLowerCase();
  }
}

/// Defines the types of fields that can be used in participant custom forms.
/// Corresponds to the PostgreSQL ENUM type `participant_field_type_enum`.
@immutable
enum ParticipantFieldType {
  textShort,
  textLong,
  email,
  phone,
  date,
  datetime, // Added from schema-enums
  selectDropdown,
  selectRadio,
  selectMultiple, // Added from schema-enums
  booleanCheckbox,
  numberInteger,
  numberDecimal, // Added from schema-enums
  fileUpload;

  static ParticipantFieldType? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'text_short':
        return ParticipantFieldType.textShort;
      case 'text_long':
        return ParticipantFieldType.textLong;
      case 'email':
        return ParticipantFieldType.email;
      case 'phone':
        return ParticipantFieldType.phone;
      case 'date':
        return ParticipantFieldType.date;
      case 'datetime':
        return ParticipantFieldType.datetime;
      case 'select_dropdown':
        return ParticipantFieldType.selectDropdown;
      case 'select_radio':
        return ParticipantFieldType.selectRadio;
      case 'select_multiple':
        return ParticipantFieldType.selectMultiple;
      case 'boolean_checkbox':
        return ParticipantFieldType.booleanCheckbox;
      case 'number_integer':
        return ParticipantFieldType.numberInteger;
      case 'number_decimal':
        return ParticipantFieldType.numberDecimal;
      case 'file_upload':
        return ParticipantFieldType.fileUpload;
      default:
        // print('Unknown ParticipantFieldType: \$value');
        return null;
    }
  }

  String toJson() {
    // Convert camelCase to snake_case for DB consistency
    return name.replaceAllMapped(RegExp(r'(?<=[a-z])([A-Z])'),
        (Match m) => '_${m.group(1)}').toLowerCase();
  }
}

/// Defines the types of entities that can be reviewed.
/// Corresponds to the PostgreSQL ENUM type `review_entity_type_enum`.
@immutable
enum ReviewEntityType {
  event,
  organization,
  product; // Added from schema-enums

  static ReviewEntityType? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'event':
        return ReviewEntityType.event;
      case 'organization':
        return ReviewEntityType.organization;
      case 'product':
        return ReviewEntityType.product;
      default:
        // print('Unknown ReviewEntityType: \$value');
        return null;
    }
  }

  String toJson() => name;
}

/// Defines the types of entities that can be saved by a user.
/// Corresponds to the PostgreSQL ENUM type `saved_item_entity_type_enum`.
@immutable
enum SavedItemEntityType {
  event,
  product,
  organization;

  static SavedItemEntityType? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'event':
        return SavedItemEntityType.event;
      case 'product':
        return SavedItemEntityType.product;
      case 'organization':
        return SavedItemEntityType.organization;
      default:
        // print('Unknown SavedItemEntityType: \$value');
        return null;
    }
  }

  String toJson() => name;
}

/// Defines the types of discounts that can be applied.
/// Corresponds to the PostgreSQL ENUM type `discount_type_enum`.
@immutable
enum DiscountType {
  percentage,
  fixedAmountCart,
  fixedAmountItem;

  static DiscountType? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'percentage':
        return DiscountType.percentage;
      case 'fixed_amount_cart':
        return DiscountType.fixedAmountCart;
      case 'fixed_amount_item':
        return DiscountType.fixedAmountItem;
      default:
        // print('Unknown DiscountType: \$value');
        return null;
    }
  }

  String toJson() {
     // Convert camelCase to snake_case for DB consistency
    return name.replaceAllMapped(RegExp(r'(?<=[a-z])([A-Z])'),
        (Match m) => '_${m.group(1)}').toLowerCase();
  }
}

/// Defines how a discount is applied.
/// Corresponds to the PostgreSQL ENUM type `discount_application_enum`.
@immutable
enum DiscountApplicationType {
  allProducts,
  specificProducts,
  specificEventTickets,
  orderTotal,
  specificCategories;

  static DiscountApplicationType? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'all_products':
        return DiscountApplicationType.allProducts;
      case 'specific_products':
        return DiscountApplicationType.specificProducts;
      case 'specific_event_tickets':
        return DiscountApplicationType.specificEventTickets;
      case 'order_total':
        return DiscountApplicationType.orderTotal;
      case 'specific_categories':
        return DiscountApplicationType.specificCategories;
      default:
        // print('Unknown DiscountApplicationType: \$value');
        return null;
    }
  }

  String toJson() {
    // Convert camelCase to snake_case for DB consistency
    return name.replaceAllMapped(RegExp(r'(?<=[a-z])([A-Z])'),
        (Match m) => '_${m.group(1)}').toLowerCase();
  }
}

/// Defines the type of a tour or trip.
/// Corresponds to the PostgreSQL ENUM type `tour_type_enum`.
@immutable
enum TourType {
  guided,
  selfGuided,
  adventure,
  cultural,
  ecoTour,
  sightseeing,
  culinary,
  wellness,
  multiDayHike,
  cityBreak,
  other;

  static TourType? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'guided':
        return TourType.guided;
      case 'self-guided':
        return TourType.selfGuided;
      case 'adventure':
        return TourType.adventure;
      case 'cultural':
        return TourType.cultural;
      case 'eco-tour':
        return TourType.ecoTour;
      case 'sightseeing':
        return TourType.sightseeing;
      case 'culinary':
        return TourType.culinary;
      case 'wellness':
        return TourType.wellness;
      case 'multi-day-hike':
        return TourType.multiDayHike;
      case 'city-break':
        return TourType.cityBreak;
      case 'other':
        return TourType.other;
      default:
        // print('Unknown TourType: \$value');
        return null;
    }
  }

  String toJson() {
     // Convert camelCase to snake_case for DB consistency
    final snakeCase = name.replaceAllMapped(RegExp(r'(?<=[a-z])([A-Z])'),
        (Match m) => '_${m.group(1)}').toLowerCase();
    // Handle specific cases that don't follow simple camel to snake
    if (this == TourType.selfGuided) return 'self-guided';
    if (this == TourType.ecoTour) return 'eco-tour';
    if (this == TourType.multiDayHike) return 'multi-day-hike';
    if (this == TourType.cityBreak) return 'city-break';
    return snakeCase;
  }
}

/// Defines the activity level of a trip or event.
/// Corresponds to the PostgreSQL ENUM type `activity_level_enum`.
@immutable
enum ActivityLevel {
  easy,
  moderate,
  challenging,
  strenuous,
  allLevels;

  static ActivityLevel? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'easy':
        return ActivityLevel.easy;
      case 'moderate':
        return ActivityLevel.moderate;
      case 'challenging':
        return ActivityLevel.challenging;
      case 'strenuous':
        return ActivityLevel.strenuous;
      case 'all-levels':
        return ActivityLevel.allLevels;
      default:
        // print('Unknown ActivityLevel: \$value');
        return null;
    }
  }

  String toJson() {
    if (this == ActivityLevel.allLevels) return 'all-levels';
    return name;
  }
} 