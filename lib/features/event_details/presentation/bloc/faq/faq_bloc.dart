import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:eventshop_cursor/shared/models/faq_model.dart';
import '../../../data/repositories/faq_repository.dart';

part 'faq_event.dart';
part 'faq_state.dart';

/// BLoC for managing event FAQs
class FaqBloc extends Bloc<FaqEvent, FaqState> {
  final FaqRepository _faqRepository;
  FaqBloc({required FaqRepository faqRepository}) : _faqRepository = faqRepository, super(FaqInitial()) {
    on<FaqRequested>(_onFaqRequested);
  }

  Future<void> _onFaqRequested(FaqRequested event, Emitter<FaqState> emit) async {
    emit(FaqLoading());
    try {
      final faqs = await _faqRepository.getFaqsForEvent(event.eventId);
      emit(FaqLoaded(faqs));
    } catch (e) {
      emit(FaqError(e.toString()));
    }
  }
}
