import 'package:hive/hive.dart';
import '../models/product_model.dart';

class ProductLocalDataSource {
  final Box box;

  ProductLocalDataSource(this.box);

  void cacheProducts(List<ProductModel> products) {
    box.put(
      'products',
      products.map((e) => e.toJson()).toList(),
    );
  }

  List<ProductModel> getCachedProducts() {
    final data = box.get('products', defaultValue: []);
    return (data as List)
        .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
