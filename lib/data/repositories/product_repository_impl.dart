import '../../core/error/exceptions.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_ds.dart';
import '../datasources/product_remote_ds.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remote;
  final ProductLocalDataSource local;
  final NetworkInfo networkInfo;

  ProductRepositoryImpl({
    required this.remote,
    required this.local,
    required this.networkInfo,
  });

  @override
  Future<List<Product>> getProducts(int page) async {
    if (await networkInfo.isConnected) {
      final products = await remote.getProducts(page);
      local.cacheProducts(products);
      return products;
    } else {
      final localProducts = await local.getCachedProducts();
      if (localProducts.isNotEmpty) {
        return localProducts;
      } else {
        throw OfflineException();
      }
    }
  }
}
