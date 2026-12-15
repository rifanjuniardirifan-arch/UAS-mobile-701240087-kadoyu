import 'package:flutter/foundation.dart';
import '../models/checkout_options.dart';
import '../models/order.dart';
import '../services/database_service.dart';
import 'cart_provider.dart';
import 'product_provider.dart';

class OrderProvider extends ChangeNotifier {
  final DatabaseService _db;
  OrderProvider({DatabaseService? db}) : _db = db ?? DatabaseService.instance;

  List<KadoyuOrder> _orders = [];
  LoadState _state = LoadState.loading;
  String _error = '';
  String _userId = '';

  List<KadoyuOrder> get orders => _orders;
  LoadState get state => _state;
  String get error => _error;

  KadoyuOrder? byId(int id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  Future<void> load(String userId) async {
    _userId = userId;
    _state = LoadState.loading;
    notifyListeners();
    try {
      _orders = await _db.getOrders(userId);
      _state = _orders.isEmpty ? LoadState.empty : LoadState.success;
    } catch (_) {
      _error = 'Gagal membaca riwayat transaksi.';
      _state = LoadState.error;
    }
    notifyListeners();
  }

  Future<void> reload() => load(_userId);

  void reset() {
    _orders = [];
    _userId = '';
    _state = LoadState.loading;
    notifyListeners();
  }

  Future<KadoyuOrder> create({
    required String userId,
    required List<CartItem> items,
    required String name,
    required String phone,
    required String address,
    required String note,
    required DeliveryOption delivery,
    required PaymentMethod payment,
  }) async {
    final orderItems = items
        .map((c) => OrderItem(
              name: c.product.name,
              category: c.product.category,
              imageUrl: c.product.imageUrl,
              price: c.product.price,
              quantity: c.quantity,
            ))
        .toList();
    final subtotal = orderItems.fold<int>(0, (s, i) => s + i.subtotal);
    final saved = await _db.insertOrder(KadoyuOrder(
      code: 'TEMP',
      userId: userId,
      createdAt: DateTime.now(),
      items: orderItems,
      customerName: name,
      phone: phone,
      address: address,
      note: note,
      delivery: delivery,
      payment: payment,
      subtotal: subtotal,
      shippingFee: delivery.fee,
      status: statusMenunggu,
    ));
    _orders = [saved, ..._orders];
    _state = LoadState.success;
    notifyListeners();
    return saved;
  }

  Future<void> setStatus(KadoyuOrder order, String status) async {
    await _db.updateStatus(order.id!, status);
    _orders = _orders.map((o) => o.id == order.id ? o.copyWith(status: status) : o).toList();
    notifyListeners();
  }

  Future<void> remove(KadoyuOrder order) async {
    await _db.deleteOrder(order.id!);
    _orders = _orders.where((o) => o.id != order.id).toList();
    if (_orders.isEmpty) _state = LoadState.empty;
    notifyListeners();
  }
}
