import '../../domain/entities/product.dart';

abstract class ProductState {}

class ProductLoading extends ProductState {
  final List<Product> oldProducts;
  final bool isFirstFetch;

  ProductLoading({this.oldProducts = const [], this.isFirstFetch = false});
}

class ProductSuccess extends ProductState {
  final List<Product> products;
  ProductSuccess(this.products);
}

class ProductEmpty extends ProductState {}

class ProductError extends ProductState {
  final String message;
  ProductError(this.message);
}

class ProductOffline extends ProductState {}
