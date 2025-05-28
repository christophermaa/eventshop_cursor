import 'package:json_annotation/json_annotation.dart';

/// Represents the various statuses an entity can have in the system.
/// Based on the `entity_status` ENUM in the database schema.
enum EntityStatus {
  // General & Common Statuses
  draft,
  pendingApproval, // e.g. event submitted by organizer
  published, // Live and visible as per visibility rules
  privatePublished, // Live but only accessible via direct link or to specific groups
  canceled, // Event or order canceled
  completed, // Event has finished
  archived, // No longer active, kept for records
  active, // General active state for users, subscriptions, etc.
  inactive, // General inactive state

  // User/Membership Specific
  pendingInvitation, // User invited to an organization

  // Subscription Specific
  trialing,
  pastDue,
  unpaid,
  incomplete, // For Stripe subscriptions that require more actions

  // Waitlist Specific
  waiting,
  notifiedAvailable,
  bookedFromWaitlist,
  expiredNotification,
  canceledByUser, // User removed themselves from waitlist

  // Ticket/Entitlement Specific
  voided,
  checkedIn,
  transferred,

  // Order/Payment Specific
  pendingPayment, // Order created, awaiting payment
  awaitingConfirmation, // Payment received, awaiting final confirmation (e.g. stock check)
  processing, // Order is being processed
  paid, // Order fully paid
  failed, // Payment failed
  partiallyRefunded,
  refunded,

  // Approval Flows (e.g. reviews, user content)
  approved,
  rejected,
  pending, // General pending state for items awaiting moderation/action

  // Other/System
  locked, // Account or resource locked

  unknown; // Fallback for unrecognized status

  /// Provides a user-friendly display name.
  /// TODO: This should be localized using AppLocalizations.
  String get displayName {
    switch (this) {
      case EntityStatus.draft: return 'Draft';
      case EntityStatus.pendingApproval: return 'Pending Approval';
      case EntityStatus.published: return 'Published';
      case EntityStatus.privatePublished: return 'Private (Published)';
      case EntityStatus.canceled: return 'Canceled';
      case EntityStatus.completed: return 'Completed';
      case EntityStatus.archived: return 'Archived';
      case EntityStatus.active: return 'Active';
      case EntityStatus.inactive: return 'Inactive';
      case EntityStatus.pendingInvitation: return 'Pending Invitation';
      case EntityStatus.trialing: return 'Trialing';
      case EntityStatus.pastDue: return 'Past Due';
      case EntityStatus.unpaid: return 'Unpaid';
      case EntityStatus.incomplete: return 'Incomplete';
      case EntityStatus.waiting: return 'Waiting';
      case EntityStatus.notifiedAvailable: return 'Notified (Available)';
      case EntityStatus.bookedFromWaitlist: return 'Booked from Waitlist';
      case EntityStatus.expiredNotification: return 'Expired Notification';
      case EntityStatus.canceledByUser: return 'Canceled by User';
      case EntityStatus.voided: return 'Voided';
      case EntityStatus.checkedIn: return 'Checked In';
      case EntityStatus.transferred: return 'Transferred';
      case EntityStatus.pendingPayment: return 'Pending Payment';
      case EntityStatus.awaitingConfirmation: return 'Awaiting Confirmation';
      case EntityStatus.processing: return 'Processing';
      case EntityStatus.paid: return 'Paid';
      case EntityStatus.failed: return 'Failed';
      case EntityStatus.partiallyRefunded: return 'Partially Refunded';
      case EntityStatus.refunded: return 'Refunded';
      case EntityStatus.approved: return 'Approved';
      case EntityStatus.rejected: return 'Rejected';
      case EntityStatus.pending: return 'Pending';
      case EntityStatus.locked: return 'Locked';
      case EntityStatus.unknown: return 'Unknown';
    }
  }

  /// Creates an [EntityStatus] from a string value (e.g., from database).
  /// Handles variations in casing and underscores/camelCase.
  static EntityStatus fromString(String? value) {
    if (value == null) return EntityStatus.unknown;
    final lowerValue = value.toLowerCase().replaceAll('_', '');
    for (EntityStatus status in EntityStatus.values) {
      if (status.name.toLowerCase() == lowerValue) {
        return status;
      }
    }
    // Additional manual mappings if direct name match fails due to schema variations
    // e.g. 'pending_approval' -> pendingApproval
    // This is mostly handled by the loop above, but can add specific cases if needed.
    return EntityStatus.unknown;
  }

  /// Gets the database-compatible string value for [EntityStatus].
  /// Converts camelCase to snake_case.
  String get dbValue {
    if (this == EntityStatus.unknown) return 'unknown'; // Or handle as error
    // Simple camelCase to snake_case, may need refinement for specific cases
    return name.replaceAllMapped(RegExp(r'[A-Z]'), (match) => '_${match.group(0)!.toLowerCase()}');
  }
}

/// JsonConverter for [EntityStatus] for use with json_serializable.
class EntityStatusConverter implements JsonConverter<EntityStatus, String> {
  const EntityStatusConverter();

  @override
  EntityStatus fromJson(String json) {
    return EntityStatus.fromString(json);
  }

  @override
  String toJson(EntityStatus object) {
    return object.dbValue;
  }
}

/// Nullable JsonConverter for [EntityStatus?].
class NullableEntityStatusConverter implements JsonConverter<EntityStatus?, String?> {
  const NullableEntityStatusConverter();

  @override
  EntityStatus? fromJson(String? json) {
    if (json == null) return null;
    return EntityStatus.fromString(json);
  }

  @override
  String? toJson(EntityStatus? object) {
    return object?.dbValue;
  }
}
