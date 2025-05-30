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
    final Map<ProductTypeEnum, List<ProductModel>> categorized = {};
    for (final product in products) {
      final type = ProductTypeEnumExtension.fromString(product.type);
      if (type != null) {
        categorized.putIfAbsent(type, () => []).add(product);
      }
    }
    return categorized;
  }
}

/// Extension to convert string to ProductTypeEnum.
extension ProductTypeEnumExtension on ProductTypeEnum {
  static ProductTypeEnum? fromString(String? value) {
    if (value == null) return null;
    for (final type in ProductTypeEnum.values) {
      if (type.toJsonValue() == value) return type;
    }
    return null;
  }
}
