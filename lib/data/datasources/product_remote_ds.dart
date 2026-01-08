import 'package:dio/dio.dart';
import '../models/product_model.dart';

class ProductRemoteDataSource {
  final Dio dio = Dio();

  Future<List<ProductModel>> getProducts(int page) async {
    final response = await dio.get(
      'https://dummyjson.com/products',
      queryParameters: {'limit': 10, 'skip': (page - 1) * 10},
    );

    return (response.data['products'] as List)
        .map((e) => ProductModel.fromJson(e))
        .toList();
  }
}
