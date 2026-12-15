import 'dart:convert';
import 'checkout_options.dart';

const statusMenunggu = 'Menunggu konfirmasi';
const statusSelesai = 'Selesai';
const statusBatal = 'Dibatalkan';

class OrderItem {
  final String name;
  final String category;
  final String imageUrl;
  final int price;
  final int quantity;

  const OrderItem({
    required this.name,
    required this.category,
    required this.imageUrl,
    required this.price,
    required this.quantity,
  });

  int get subtotal => price * quantity;

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        name: json['name'] as String,
        category: json['category'] as String,
        imageUrl: (json['imageUrl'] ?? '') as String,
        price: json['price'] as int,
        quantity: json['quantity'] as int,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'category': category,
        'imageUrl': imageUrl,
        'price': price,
        'quantity': quantity,
      };
}

class KadoyuOrder {
  final int? id;
  final String code;
  final String userId;
  final DateTime createdAt;
  final List<OrderItem> items;
  final String customerName;
  final String phone;
  final String address;
  final String note;
  final DeliveryOption delivery;
  final PaymentMethod payment;
  final int subtotal;
  final int shippingFee;
  final String status;

  const KadoyuOrder({
    this.id,
    required this.code,
    required this.userId,
    required this.createdAt,
    required this.items,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.note,
    required this.delivery,
    required this.payment,
    required this.subtotal,
    required this.shippingFee,
    required this.status,
  });

  int get total => subtotal + shippingFee;
  int get itemCount => items.fold<int>(0, (s, i) => s + i.quantity);

  static String makeCode(DateTime d, int id) {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'KDY-${d.year}${two(d.month)}${two(d.day)}-${id.toString().padLeft(3, '0')}';
  }

  KadoyuOrder copyWith({int? id, String? code, String? status}) => KadoyuOrder(
        id: id ?? this.id,
        code: code ?? this.code,
        userId: userId,
        createdAt: createdAt,
        items: items,
        customerName: customerName,
        phone: phone,
        address: address,
        note: note,
        delivery: delivery,
        payment: payment,
        subtotal: subtotal,
        shippingFee: shippingFee,
        status: status ?? this.status,
      );

  factory KadoyuOrder.fromMap(Map<String, Object?> m) => KadoyuOrder(
        id: m['id'] as int?,
        code: m['code'] as String,
        userId: m['user_id'] as String,
        createdAt: DateTime.parse(m['created_at'] as String),
        items: (jsonDecode(m['items'] as String) as List<dynamic>)
            .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        customerName: m['customer_name'] as String,
        phone: m['phone'] as String,
        address: m['address'] as String,
        note: m['note'] as String,
        delivery: DeliveryOption.values.byName(m['delivery'] as String),
        payment: PaymentMethod.values.byName(m['payment'] as String),
        subtotal: m['subtotal'] as int,
        shippingFee: m['shipping_fee'] as int,
        status: m['status'] as String,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'code': code,
        'user_id': userId,
        'created_at': createdAt.toIso8601String(),
        'customer_name': customerName,
        'phone': phone,
        'address': address,
        'note': note,
        'delivery': delivery.name,
        'payment': payment.name,
        'subtotal': subtotal,
        'shipping_fee': shippingFee,
        'status': status,
        'items': jsonEncode(items.map((e) => e.toJson()).toList()),
      };
}
