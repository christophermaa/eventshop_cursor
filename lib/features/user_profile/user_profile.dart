/// Barrel file for user_profile feature.

// Export models
export 'data/models/profile_model.dart';
export 'data/models/user_settings_model.dart';

// Export repositories
export 'data/repositories/user_profile_repository.dart';

// Export BLoCs
export 'presentation/bloc/profile_bloc/profile_bloc.dart';
export 'presentation/bloc/profile_bloc/profile_event.dart';
export 'presentation/bloc/profile_bloc/profile_state.dart';
export 'presentation/bloc/settings_bloc/settings_bloc.dart';
export 'presentation/bloc/settings_bloc/settings_event.dart';
export 'presentation/bloc/settings_bloc/settings_state.dart';

// Export screens
export 'presentation/screens/profile_screen.dart';
export 'presentation/screens/edit_profile_screen.dart';
export 'presentation/screens/account_settings_screen.dart';

// Export widgets
export 'presentation/widgets/profile_avatar_widget.dart';
export 'presentation/widgets/profile_summary_widget.dart';
export 'presentation/widgets/settings_group_widget.dart';
export 'presentation/widgets/setting_tile_widget.dart';
export 'presentation/widgets/notification_preferences_widget.dart'; 