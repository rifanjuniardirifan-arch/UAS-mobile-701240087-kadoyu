import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';

enum LoadState { loading, success, empty, error }

class ProductProvider extends ChangeNotifier {
  final ApiService _api;
  ProductProvider({ApiService? api}) : _api = api ?? ApiService();

  List<Product> _all = [];
  LoadState _state = LoadState.loading;
  String _error = '';
  String _query = '';
  String _category = 'Semua';

  LoadState get state => _state;
  String get error => _error;
  String get category => _category;

  List<String> get categories => ['Semua', ..._all.map((p) => p.category).toSet()];

  List<Product> get filtered {
    final q = _query.toLowerCase();
    return _all.where((p) {
      final matchQuery = p.name.toLowerCase().contains(q) || p.category.toLowerCase().contains(q);
      final matchCategory = _category == 'Semua' || p.category == _category;
      return matchQuery && matchCategory;
    }).toList();
  }

  Future<void> load() async {
    _state = LoadState.loading;
    notifyListeners();
    try {
      _all = await _api.fetchProducts();
      _state = _all.isEmpty ? LoadState.empty : LoadState.success;
    } on ApiException catch (e) {
      _error = e.message;
      _state = LoadState.error;
    } catch (_) {
      _error = 'Terjadi kesalahan tak terduga.';
      _state = LoadState.error;
    }
    notifyListeners();
  }

  void setQuery(String v) {
    _query = v;
    notifyListeners();
  }

  void setCategory(String v) {
    _category = v;
    notifyListeners();
  }
}
