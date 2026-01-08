import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../core/error/exceptions.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_products.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProducts getProducts;
  int page = 1;
  List<Product> _allProducts = []; // Private cache for all loaded products
  bool _hasReachedMax = false;

  ProductBloc(this.getProducts) : super(ProductLoading(isFirstFetch: true)) {
    on<FetchProducts>(_onFetchProducts, transformer: droppable());
    on<RefreshProducts>(_onRefreshProducts);
    on<SearchProducts>(_onSearchProducts, transformer: restartable());
  }

  Future<void> _onFetchProducts(
      FetchProducts event, Emitter<ProductState> emit) async {
    if (_hasReachedMax) return;

    // Emit loading state for pagination
    if (state is ProductSuccess) {
      emit(ProductLoading(oldProducts: (state as ProductSuccess).products, isFirstFetch: false));
    }

    try {
      final products = await getProducts(page);
      if (products.isEmpty) {
        _hasReachedMax = true;
        emit(ProductSuccess(_allProducts));
      } else {
        page++;
        _allProducts.addAll(products);
        emit(ProductSuccess(_allProducts));
      }
    } on OfflineException {
      emit(ProductOffline());
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> _onRefreshProducts(
      RefreshProducts event, Emitter<ProductState> emit) async {
    page = 1;
    _allProducts = [];
    _hasReachedMax = false;
    // Set state to initial loading and trigger a fetch
    emit(ProductLoading(isFirstFetch: true));
    add(FetchProducts());
  }

  Future<void> _onSearchProducts(
      SearchProducts event, Emitter<ProductState> emit) async {
    // This delay provides a debounce effect thanks to the `restartable` transformer.
    // If a new SearchProducts event comes in, the previous one is cancelled.
    await Future.delayed(const Duration(milliseconds: 500));

    if (event.query.isEmpty) {
      emit(ProductSuccess(_allProducts));
      return;
    }

    final filtered = _allProducts
        .where((p) =>
            p.title.toLowerCase().contains(event.query.toLowerCase()))
        .toList();

    emit(ProductSuccess(filtered));
  }
}
