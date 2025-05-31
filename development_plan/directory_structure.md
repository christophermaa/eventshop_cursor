lib
├── app.dart
├── core
│   ├── config
│   │   ├── app_config.dart
│   │   └── app_constants.dart
│   ├── error_handling
│   │   └── app_exception.dart
│   ├── navigation
│   │   ├── app_router.dart
│   │   ├── route_names.dart
│   │   └── route_parameters.dart
│   ├── network
│   │   ├── http_client.dart
│   │   └── supabase_client.dart
│   ├── services
│   │   └── local_storage_service.dart
│   ├── theme
│   │   └── app_theme.dart
│   └── utils
│       ├── date_formatter.dart
│       ├── format_price_util.dart
│       ├── json_converters.dart
│       └── simple_bloc_observer.dart
├── features
│   ├── authentication
│   │   ├── authentication.dart
│   │   ├── data
│   │   │   ├── models
│   │   │   │   ├── auth_models.dart
│   │   │   │   └── user_model.dart
│   │   │   └── repositories
│   │   │       ├── auth_repository.dart
│   │   │       └── auth_repository_impl.dart
│   │   └── presentation
│   │       ├── bloc
│   │       │   ├── auth_bloc
│   │       │   │   ├── auth_bloc.dart
│   │       │   │   ├── auth_event.dart
│   │       │   │   └── auth_state.dart
│   │       │   ├── change_password_bloc
│   │       │   │   ├── change_password_bloc.dart
│   │       │   │   ├── change_password_event.dart
│   │       │   │   └── change_password_state.dart
│   │       │   ├── forgot_password_bloc
│   │       │   │   ├── forgot_password_bloc.dart
│   │       │   │   ├── forgot_password_event.dart
│   │       │   │   └── forgot_password_state.dart
│   │       │   ├── login_bloc
│   │       │   │   ├── login_bloc.dart
│   │       │   │   ├── login_event.dart
│   │       │   │   └── login_state.dart
│   │       │   ├── onboarding_bloc
│   │       │   │   ├── onboarding_bloc.dart
│   │       │   │   ├── onboarding_event.dart
│   │       │   │   └── onboarding_state.dart
│   │       │   ├── otp_bloc
│   │       │   │   ├── otp_bloc.dart
│   │       │   │   ├── otp_event.dart
│   │       │   │   └── otp_state.dart
│   │       │   ├── reset_password_bloc
│   │       │   │   ├── reset_password_bloc.dart
│   │       │   │   ├── reset_password_event.dart
│   │       │   │   └── reset_password_state.dart
│   │       │   └── signup_bloc
│   │       │       ├── signup_bloc.dart
│   │       │       ├── signup_event.dart
│   │       │       └── signup_state.dart
│   │       ├── screens
│   │       │   ├── change_password_screen.dart
│   │       │   ├── forgot_password_screen.dart
│   │       │   ├── login_screen.dart
│   │       │   ├── onboarding
│   │       │   │   ├── onboarding_consents_screen.dart
│   │       │   │   ├── onboarding_preferences_screen.dart
│   │       │   │   └── onboarding_profile_details_screen.dart
│   │       │   ├── otp_verification_screen.dart
│   │       │   ├── reset_password_screen.dart
│   │       │   └── signup_screen.dart
│   │       └── widgets
│   │           ├── auth_form_field.dart
│   │           ├── otp_input_widget.dart
│   │           └── social_auth_button.dart
│   ├── booking
│   │   ├── booking.dart
│   │   ├── data
│   │   │   ├── models
│   │   │   │   ├── client_cart_item_model.dart
│   │   │   │   ├── client_cart_model.dart
│   │   │   │   ├── custom_field_value_model.dart
│   │   │   │   ├── order_summary_model.dart
│   │   │   │   ├── payment_intent_request_model.dart
│   │   │   │   ├── payment_intent_response_model.dart
│   │   │   │   └── persistent_cart_models.dart
│   │   │   └── repositories
│   │   │       └── booking_repository.dart
│   │   └── presentation
│   │       ├── bloc
│   │       │   ├── cart_bloc
│   │       │   │   ├── cart_bloc.dart
│   │       │   │   ├── cart_event.dart
│   │       │   │   └── cart_state.dart
│   │       │   ├── checkout_bloc
│   │       │   │   ├── checkout_bloc.dart
│   │       │   │   ├── checkout_event.dart
│   │       │   │   └── checkout_state.dart
│   │       │   └── ticket_config_bloc
│   │       │       ├── ticket_config_bloc.dart
│   │       │       ├── ticket_config_event.dart
│   │       │       └── ticket_config_state.dart
│   │       ├── screens
│   │       │   ├── attendee_details_flow
│   │       │   │   ├── attendee_details_main_screen.dart
│   │       │   │   └── widgets
│   │       │   │       ├── attendee_ticket_form_section_widget.dart
│   │       │   │       └── dynamic_form_field_widget.dart
│   │       │   ├── cart_screen
│   │       │   │   ├── cart_screen.dart
│   │       │   │   └── widgets
│   │       │   │       ├── cart_item_card_widget.dart
│   │       │   │       ├── cart_summary_widget.dart
│   │       │   │       └── empty_cart_widget.dart
│   │       │   ├── order_confirmation_screen
│   │       │   │   ├── order_confirmation_screen.dart
│   │       │   │   └── widgets
│   │       │   ├── payment_screen
│   │       │   │   ├── payment_screen.dart
│   │       │   │   └── widgets
│   │       │   ├── product_config_flow
│   │       │   │   ├── configure_ticket_main_screen.dart
│   │       │   │   └── widgets
│   │       │   │       ├── addon_selection_step_view_widget.dart
│   │       │   │       ├── attendee_name_step_view_widget.dart
│   │       │   │       ├── configured_item_summary_widget.dart
│   │       │   │       └── tier_selection_step_view_widget.dart
│   │       │   └── review_order_screen
│   │       │       ├── review_order_screen.dart
│   │       │       └── widgets
│   │       │           └── order_summary_widget.dart
│   │       └── widgets
│   │           └── product_price_display_widget.dart
│   ├── events_discovery
│   │   ├── data
│   │   │   ├── models
│   │   │   │   ├── category_model.dart
│   │   │   │   └── event_filter_model.dart
│   │   │   └── repositories
│   │   │       ├── category_repository.dart
│   │   │       ├── category_repository_impl.dart
│   │   │       ├── event_discovery_repository.dart
│   │   │       └── event_discovery_repository_impl.dart
│   │   ├── events_discovery.dart
│   │   └── presentation
│   │       ├── bloc
│   │       │   ├── event_list_bloc
│   │       │   │   ├── event_list_bloc.dart
│   │       │   │   ├── event_list_event.dart
│   │       │   │   └── event_list_state.dart
│   │       │   ├── ranked_event_list_bloc.dart
│   │       │   ├── ranked_event_list_event.dart
│   │       │   └── ranked_event_list_state.dart
│   │       ├── screens
│   │       │   └── discovery_screen.dart
│   │       └── widgets
│   │           ├── event_carousel_widget.dart
│   │           ├── hero_section_widget.dart
│   │           └── ranked_event_list_widget.dart
│   ├── event_details
│   │   ├── data
│   │   │   ├── models
│   │   │   └── repositories
│   │   │       ├── event_detail_repository.dart
│   │   │       ├── faq_repository.dart
│   │   │       ├── itinerary_repository.dart
│   │   │       └── product_repository.dart
│   │   ├── event_details.dart
│   │   └── presentation
│   │       ├── bloc
│   │       │   ├── event_detail_bloc.dart
│   │       │   ├── event_detail_event.dart
│   │       │   ├── event_detail_state.dart
│   │       │   ├── faq
│   │       │   │   ├── faq_bloc.dart
│   │       │   │   ├── faq_event.dart
│   │       │   │   └── faq_state.dart
│   │       │   ├── itinerary
│   │       │   │   ├── itinerary_bloc.dart
│   │       │   │   ├── itinerary_event.dart
│   │       │   │   └── itinerary_state.dart
│   │       │   ├── product
│   │       │   │   ├── product_bloc.dart
│   │       │   │   ├── product_event.dart
│   │       │   │   └── product_state.dart
│   │       │   └── trip_detail
│   │       │       ├── trip_detail_bloc.dart
│   │       │       ├── trip_detail_event.dart
│   │       │       └── trip_detail_state.dart
│   │       ├── screens
│   │       │   └── event_detail_screen.dart
│   │       └── widgets
│   │           ├── sections
│   │           │   ├── event_book_now_button.dart
│   │           │   ├── event_datetime_section.dart
│   │           │   ├── event_description_section.dart
│   │           │   ├── event_hero_image.dart
│   │           │   ├── event_location_section.dart
│   │           │   ├── event_organizer_section.dart
│   │           │   └── event_title_section.dart
│   │           └── tabs
│   │               ├── activities_tab
│   │               │   └── activities_tab.dart
│   │               ├── faq_tab
│   │               │   └── faq_tab.dart
│   │               ├── generic_details_tab
│   │               │   └── generic_details_tab.dart
│   │               ├── itinerary_tab
│   │               │   ├── itinerary_day_section.dart
│   │               │   ├── itinerary_icon_mapper.dart
│   │               │   ├── itinerary_item_tile.dart
│   │               │   ├── itinerary_tab.dart
│   │               │   └── itinerary_time_group.dart
│   │               ├── overview_tab
│   │               │   └── overview_tab.dart
│   │               ├── tickets_tab
│   │               │   └── tickets_tab.dart
│   │               └── trip_info_tab
│   │                   ├── accommodation_section.dart
│   │                   ├── highlights_section.dart
│   │                   ├── key_destinations_list_section.dart
│   │                   ├── key_information_section.dart
│   │                   ├── other_trip_details_section.dart
│   │                   ├── transportation_section.dart
│   │                   ├── trip_info_tab.dart
│   │                   └── trip_overview_section.dart
│   ├── messages
│   │   └── presentation
│   │       └── screens
│   │           └── messages_screen.dart
│   ├── organization_admin
│   │   ├── core
│   │   │   └── .gitkeep
│   │   ├── data
│   │   │   ├── .gitkeep
│   │   │   └── org_admin_main_repository.dart
│   │   ├── organization_admin.dart
│   │   ├── presentation
│   │   │   ├── bloc
│   │   │   │   ├── .gitkeep
│   │   │   │   └── org_dashboard_bloc.dart
│   │   │   ├── screens
│   │   │   │   ├── .gitkeep
│   │   │   │   └── org_dashboard_screen.dart
│   │   │   └── widgets
│   │   │       └── .gitkeep
│   │   └── sub_features
│   │       ├── event_management
│   │       │   ├── data
│   │       │   │   ├── .gitkeep
│   │       │   │   └── event_crud_repository.dart
│   │       │   └── presentation
│   │       │       ├── bloc
│   │       │       │   └── .gitkeep
│   │       │       └── screens
│   │       │           └── .gitkeep
│   │       └── product_management
│   │           ├── data
│   │           │   └── .gitkeep
│   │           └── presentation
│   │               ├── bloc
│   │               │   └── .gitkeep
│   │               └── screens
│   │                   └── .gitkeep
│   ├── platform_admin
│   │   ├── data
│   │   │   └── .gitkeep
│   │   ├── platform_admin.dart
│   │   └── presentation
│   │       ├── bloc
│   │       │   └── .gitkeep
│   │       ├── screens
│   │       │   └── .gitkeep
│   │       └── widgets
│   │           └── .gitkeep
│   ├── search
│   │   ├── data
│   │   │   ├── models
│   │   │   │   ├── category_model.dart
│   │   │   │   └── event_filter_model.dart
│   │   │   └── repositories
│   │   │       ├── category_repository.dart
│   │   │       ├── category_repository_impl.dart
│   │   │       ├── event_search_repository.dart
│   │   │       └── event_search_repository_impl.dart
│   │   └── presentation
│   │       ├── bloc
│   │       │   ├── event_filter_bloc
│   │       │   │   ├── event_filter_bloc.dart
│   │       │   │   ├── event_filter_event.dart
│   │       │   │   └── event_filter_state.dart
│   │       │   └── event_search_bloc
│   │       │       ├── event_search_bloc.dart
│   │       │       ├── event_search_event.dart
│   │       │       └── event_search_state.dart
│   │       ├── screens
│   │       │   └── search_screen.dart
│   │       └── widgets
│   │           ├── category_chip_list_widget.dart
│   │           ├── event_list_widget.dart
│   │           ├── filter_bar_widget.dart
│   │           ├── filter_drawer_widget.dart
│   │           └── loading
│   ├── splash
│   │   ├── presentation
│   │   │   └── screens
│   │   │       └── splash_screen.dart
│   │   └── splash.dart
│   ├── user_orders
│   │   └── data
│   │       └── models
│   │           └── .gitkeep
│   ├── user_profile
│   │   ├── data
│   │   │   ├── models
│   │   │   │   ├── profile_model.dart
│   │   │   │   └── user_settings_model.dart
│   │   │   └── repositories
│   │   │       └── user_profile_repository.dart
│   │   ├── presentation
│   │   │   ├── bloc
│   │   │   │   ├── profile_bloc
│   │   │   │   │   ├── profile_bloc.dart
│   │   │   │   │   ├── profile_event.dart
│   │   │   │   │   └── profile_state.dart
│   │   │   │   └── settings_bloc
│   │   │   │       ├── settings_bloc.dart
│   │   │   │       ├── settings_event.dart
│   │   │   │       └── settings_state.dart
│   │   │   ├── screens
│   │   │   │   ├── account_settings_screen.dart
│   │   │   │   ├── edit_profile_screen.dart
│   │   │   │   └── profile_screen.dart
│   │   │   └── widgets
│   │   │       ├── notification_preferences_widget.dart
│   │   │       ├── profile_avatar_widget.dart
│   │   │       ├── profile_summary_widget.dart
│   │   │       ├── settings_group_widget.dart
│   │   │       └── setting_tile_widget.dart
│   │   └── user_profile.dart
│   └── user_tickets
│       ├── data
│       │   ├── models
│       │   │   ├── .gitkeep
│       │   │   └── user_tickets_models.dart
│       │   └── user_tickets_repository.dart
│       ├── presentation
│       │   ├── bloc
│       │   │   ├── .gitkeep
│       │   │   └── my_tickets_bloc.dart
│       │   ├── screens
│       │   │   ├── .gitkeep
│       │   │   ├── my_tickets_screen.dart
│       │   │   └── user_tickets_screen.dart
│       │   └── widgets
│       │       └── .gitkeep
│       └── user_tickets.dart
├── main.dart
└── shared
    ├── localization
    │   └── l10n
    │       ├── app_en.arb
    │       ├── app_fi.arb
    │       ├── app_localizations.dart
    │       ├── app_localizations_en.dart
    │       └── app_localizations_fi.dart
    ├── models
    │   ├── enum
    │   │   ├── activity_level_enum.dart
    │   │   ├── discount_application_enum.dart
    │   │   ├── discount_type_enum.dart
    │   │   ├── entity_status_enum.dart
    │   │   ├── event_category_enum.dart
    │   │   ├── itinerary_item_type_enum.dart
    │   │   ├── organization_role.dart
    │   │   ├── participant_field_type_enum.dart
    │   │   ├── product_type_enum.dart
    │   │   ├── review_entity_type_enum.dart
    │   │   ├── saved_item_entity_type_enum.dart
    │   │   ├── tour_type_enum.dart
    │   │   └── visibility_enum.dart
    │   ├── event_model.dart
    │   ├── faq_model.dart
    │   ├── generated
    │   ├── itinerary_item_model.dart
    │   ├── key_information_section_item_model.dart
    │   ├── key_information_section_item_model.g.dart
    │   ├── meeting_point_details_model.dart
    │   ├── meeting_point_details_model.g.dart
    │   ├── navigation_destination_model.dart
    │   ├── product_model.dart
    │   ├── product_model.g.dart
    │   ├── trip_details_model.dart
    │   ├── trip_details_model.g.dart
    │   └── user_model.dart
    ├── utils
    └── widgets
        ├── app_bars
        │   └── custom_app_bar.dart
        ├── buttons
        │   ├── auth_gradient_button.dart
        │   ├── favorite_icon_widget.dart
        │   └── primary_button.dart
        ├── events
        │   ├── event_bar_widget.dart
        │   └── event_card_widget.dart
        ├── fields
        │   ├── custom_text_form_field.dart
        │   └── search_bar_widget.dart
        ├── loading
        │   ├── event_bar_shimmer.dart
        │   ├── event_card_shimmer.dart
        │   ├── event_list_shimmer.dart
        │   └── loading_indicator.dart
        ├── navigation
        │   ├── app_drawer.dart
        │   └── main_scaffold.dart
        ├── products
        │   ├── activity_list_item_widget.dart
        │   ├── merchandise_list_item_widget.dart
        │   ├── rental_list_item_widget.dart
        │   └── service_list_item_widget.dart
        └── selectors
            └── location_selector_widget.dart
