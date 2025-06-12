import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/shared/models/product_model.dart';
import 'package:eventshop_cursor/shared/models/enum/product_type_enum.dart';
import 'package:eventshop_cursor/features/event_details/data/repositories/product_repository.dart';
import 'product_event.dart';
import 'product_state.dart';

/// BLoC for loading and categorizing products for an event.
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository productRepository;

  ProductBloc({required this.productRepository}) : super(ProductInitial()) {
    on<LoadProductsRequested>(_onLoadProductsRequested);
  }

  Future<void> _onLoadProductsRequested(
    LoadProductsRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoadInProgress());
    try {
      final products = await productRepository.getProductsForEvent(event.eventId);
      final categorized = _categorizeProducts(products);
      emit(ProductLoadSuccess(
        allProducts: products,
        categorizedProducts: categorized,
      ));
    } catch (e) {
      emit(ProductLoadFailure('Failed to load products. Please try again.'));
    }
  }

  /// Groups products by ProductTypeEnum.
  Map<ProductTypeEnum, List<ProductModel>> _categorizeProducts(List<ProductModel> products) {
    return products.groupListsBy((product) => product.type);
  }
}
