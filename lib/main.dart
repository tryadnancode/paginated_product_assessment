import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/network/network_info.dart';
import 'data/datasources/product_local_ds.dart';
import 'data/datasources/product_remote_ds.dart';
import 'data/repositories/product_repository_impl.dart';
import 'domain/usecases/get_products.dart';
import 'presentation/bloc/product_bloc.dart';
import 'presentation/pages/product_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final box = await Hive.openBox('productsBox');

  runApp(MyApp(box));
}

class MyApp extends StatelessWidget {
  final box;
  const MyApp(this.box, {super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ProductBloc(
            GetProducts(
              ProductRepositoryImpl(
                remote: ProductRemoteDataSource(),
                local: ProductLocalDataSource(box),
                networkInfo: NetworkInfoImpl(),
              ),
            ),
          ),
        ),
      ],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ProductPage(),
      ),
    );
  }
}
