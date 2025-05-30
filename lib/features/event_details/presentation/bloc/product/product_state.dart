import 'package:equatable/equatable.dart';
import 'package:eventshop_cursor/shared/models/product_model.dart';
import 'package:eventshop_cursor/shared/models/enum/product_type_enum.dart';

/// States for ProductBloc.
abstract class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any loading.
class ProductInitial extends ProductState {}

/// Loading state while fetching products.
class ProductLoadInProgress extends ProductState {}

/// Success state with all and categorized products.
class ProductLoadSuccess extends ProductState {
  final List<ProductModel> allProducts;
  final Map<ProductTypeEnum, List<ProductModel>> categorizedProducts;

  const ProductLoadSuccess({
    required this.allProducts,
    required this.categorizedProducts,
  });

  @override
  List<Object?> get props => [allProducts, categorizedProducts];
}

/// Error state with a user-friendly message.
class ProductLoadFailure extends ProductState {
  final String errorMessage;

  const ProductLoadFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}
