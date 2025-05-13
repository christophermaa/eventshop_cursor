import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';

/// {@template simple_bloc_observer}
/// A simple [BlocObserver] that logs all BLoC events, transitions, and errors.
/// {@endtemplate}
class SimpleBlocObserver extends BlocObserver {
  /// {@macro simple_bloc_observer}
  SimpleBlocObserver();

  final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 1,
      errorMethodCount: 5,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      printTime: true,
    ),
  );

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    _logger.d('onEvent -- ${bloc.runtimeType}, Event: ${event.runtimeType}');
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    if (change.nextState.toString().contains('Error')) {
      _logger.e(
          'onChange -- ${bloc.runtimeType}, Current: ${change.currentState.runtimeType}, Next: ${change.nextState.runtimeType}');
    } else if (change.nextState.toString().contains('Success') ||
        change.nextState.toString().contains('Authenticated') ||
        change.nextState.toString().contains('Loaded')) {
      _logger.i(
          'onChange -- ${bloc.runtimeType}, Current: ${change.currentState.runtimeType}, Next: ${change.nextState.runtimeType}');
    } else {
      _logger.d(
          'onChange -- ${bloc.runtimeType}, Current: ${change.currentState.runtimeType}, Next: ${change.nextState.runtimeType}');
    }
  }

  @override
  void onTransition(
      Bloc<dynamic, dynamic> bloc, Transition<dynamic, dynamic> transition) {
    super.onTransition(bloc, transition);
    _logger.d(
        'onTransition -- ${bloc.runtimeType}, Event: ${transition.event.runtimeType}, Current: ${transition.currentState.runtimeType}, Next: ${transition.nextState.runtimeType}');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    _logger.e('onError -- ${bloc.runtimeType}', error: error, stackTrace: stackTrace);
    super.onError(bloc, error, stackTrace);
  }
} 