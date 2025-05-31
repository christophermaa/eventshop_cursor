## ENUM Types

This section defines custom ENUM types used throughout the schema.

### Canonical Database Enums

Below are the 13 canonical enums defined in the database and represented in Dart. Each table lists the DB enum name and its values.

#### organization_role
| Value   |
|---------|
| owner   |
| admin   |
| editor  |
| viewer  |
| finance |

#### entity_status
| Value                   |
|-------------------------|
| draft                   |
| pending_approval        |
| pending_invitation      |
| active                  |
| inactive                |
| private_published       |
| published               |
| unlisted                |
| canceled                |
| completed               |
| archived                |
| voided                  |
| checked_in              |
| trialing                |
| past_due                |
| unpaid                  |
| incomplete              |
| pending_payment         |
| awaiting_confirmation   |
| processing              |
| paid                    |
| failed                  |
| partially_refunded      |
| refunded                |
| waiting                 |
| notified_available      |
| booked_from_waitlist    |
| expired_notification    |
| canceled_by_user        |
| approved                |
| rejected                |
| pending                 |
| locked                  |

#### event_category_enum
| Value         |
|---------------|
| trip          |
| concert       |
| workshop      |
| conference    |
| student_event |
| general_event |
| online_event  |
| sports        |
| community     |

#### product_type_enum
| Value                |
|----------------------|
| ticket_base          |
| ticket_tier          |
| addon_activity       |
| addon_rental         |
| addon_service        |
| addon_food_bev       |
| merchandise_event    |
| merchandise_org      |

#### participant_field_type_enum
| Value           |
|-----------------|
| text_short      |
| text_long       |
| email           |
| phone           |
| date            |
| select_single   |
| select_multiple |
| checkbox        |
| number          |
| file_upload     |

#### review_entity_type_enum
| Value        |
|--------------|
| event        |
| organization |
| product      |

#### saved_item_entity_type_enum
| Value        |
|--------------|
| event        |
| product      |
| organization |

#### discount_type_enum
| Value            |
|------------------|
| percentage       |
| fixed_amount_cart|
| fixed_amount_item|

#### discount_application_enum
| Value                  |
|------------------------|
| all_products           |
| specific_products      |
| specific_event_tickets |
| order_total            |
| specific_categories    |

#### visibility_enum
| Value                |
|----------------------|
| public               |
| unlisted             |
| private_invite_only  |

#### itinerary_item_type_enum
| Value                      |
|----------------------------|
| activity                   |
| meal                       |
| transfer                   |
| accommodation_checkin       |
| accommodation_checkout      |
| free_time                  |
| briefing                   |
| flight                     |
| custom                     |
| accommodation_check_in_out  |
| train_journey              |
| boat_trip                  |
| guided_tour_slot           |
| workshop_session           |
| free_time_slot             |
| briefing_session           |
| debriefing_session         |
| custom_point_of_interest   |
| transit_connection         |
| other                      |

#### tour_type_enum
| Value           |
|-----------------|
| guided          |
| self-guided     |
| adventure       |
| cultural        |
| eco-tour        |
| sightseeing     |
| culinary        |
| wellness        |
| multi-day-hike  |
| city-break      |
| other           |

#### activity_level_enum
| Value      |
|------------|
| easy       |
| moderate   |
| challenging|
| strenuous  |
| all-levels |