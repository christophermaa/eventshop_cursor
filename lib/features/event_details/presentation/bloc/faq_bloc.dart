import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:eventshop_cursor/shared/models/faq_model.dart';
import '../../data/event_detail_repository.dart';

part 'faq_event.dart';
part 'faq_state.dart';

/// BLoC for managing event FAQs
class FaqBloc extends Bloc<FaqEvent, FaqState> {
  final EventDetailRepository repository;
  FaqBloc({required this.repository}) : super(FaqInitial()) {
    on<FaqRequested>(_onFaqRequested);
  }

  Future<void> _onFaqRequested(FaqRequested event, Emitter<FaqState> emit) async {
    emit(FaqLoading());
    try {
      final faqs = await repository.getFaqsForEvent(event.eventId);
      emit(FaqLoaded(faqs));
    } catch (e) {
      emit(FaqError(e.toString()));
    }
  }
}
