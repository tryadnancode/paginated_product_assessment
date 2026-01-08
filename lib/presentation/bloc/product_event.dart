abstract class ProductEvent {}

class FetchProducts extends ProductEvent {}

class RefreshProducts extends ProductEvent {}

class SearchProducts extends ProductEvent {
  final String query;
  SearchProducts(this.query);
}
