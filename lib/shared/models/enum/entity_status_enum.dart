
/// Defines the various statuses an entity can have across the platform.
/// Corresponds to the PostgreSQL ENUM type `entity_status`.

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

  static EntityStatus? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'draft': return EntityStatus.draft;
      case 'pendingapproval': return EntityStatus.pendingApproval;
      case 'pending': return EntityStatus.pending;
      case 'locked': return EntityStatus.locked;
      case 'approved': return EntityStatus.approved;
      case 'rejected': return EntityStatus.rejected;
      case 'pendinginvitation': return EntityStatus.pendingInvitation;
      case 'active': return EntityStatus.active;
      case 'inactive': return EntityStatus.inactive;
      case 'privatepublished': return EntityStatus.privatePublished;
      case 'published': return EntityStatus.published;
      case 'unlisted': return EntityStatus.unlisted;
      case 'canceled': return EntityStatus.canceled;
      case 'completed': return EntityStatus.completed;
      case 'archived': return EntityStatus.archived;
      case 'voided': return EntityStatus.voided;
      case 'checkedin': return EntityStatus.checkedIn;
      case 'transferred': return EntityStatus.transferred;
      case 'trialing': return EntityStatus.trialing;
      case 'pastdue': return EntityStatus.pastDue;
      case 'unpaid': return EntityStatus.unpaid;
      case 'incomplete': return EntityStatus.incomplete;
      case 'pendingpayment': return EntityStatus.pendingPayment;
      case 'awaitingconfirmation': return EntityStatus.awaitingConfirmation;
      case 'processing': return EntityStatus.processing;
      case 'paid': return EntityStatus.paid;
      case 'failed': return EntityStatus.failed;
      case 'partiallyrefunded': return EntityStatus.partiallyRefunded;
      case 'refunded': return EntityStatus.refunded;
      case 'waiting': return EntityStatus.waiting;
      case 'notifiedavailable': return EntityStatus.notifiedAvailable;
      case 'bookedfromwaitlist': return EntityStatus.bookedFromWaitlist;
      case 'expirednotification': return EntityStatus.expiredNotification;
      case 'canceledbyuser': return EntityStatus.canceledByUser;
      default: return null;
    }
  }

  String toJson() => name;
}
