import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../providers/cart_provider.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/product_image.dart';
import '../widgets/state_views.dart';
import 'checkout_page.dart';
import 'order_detail_page.dart';

class CartPage extends StatelessWidget {
  final VoidCallback onOrdered;
  const CartPage({super.key, required this.onOrdered});

  Future<void> _checkout(BuildContext context) async {
    final nav = Navigator.of(context);
    final order = await nav.push<KadoyuOrder>(MaterialPageRoute(builder: (_) => const CheckoutPage()));
    if (order == null) return;
    onOrdered();
    nav.push(MaterialPageRoute(builder: (_) => OrderDetailPage(orderId: order.id!, justOrdered: true)));
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    if (cart.isEmpty) {
      return const EmptyView(
        icon: Icons.shopping_cart_outlined,
        title: 'Keranjang masih kosong',
        subtitle: 'Yuk pilih aksesoris favoritmu di katalog',
      );
    }
    final items = cart.items;
    return Column(children: [
      Expanded(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) => _CartTile(item: items[i]),
        ),
      ),
      Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: kBorder))),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Subtotal (${cart.totalQuantity} barang)', style: const TextStyle(color: Colors.black54, fontSize: 12)),
              Text(rupiah(cart.subtotal), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kPrimaryDark)),
            ]),
          ),
          FilledButton.icon(
            onPressed: () => _checkout(context),
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Checkout'),
          ),
        ]),
      ),
    ]);
  }
}

class _CartTile extends StatelessWidget {
  final CartItem item;
  const _CartTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    final p = item.product;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: kBorder)),
      child: Row(children: [
        SizedBox(width: 78, height: 78, child: ProductImage.named(name: p.name, category: p.category, imageUrl: p.imageUrl, radius: 14)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, color: kInk)),
            Text(p.category, style: const TextStyle(color: Colors.black45, fontSize: 12)),
            const SizedBox(height: 4),
            Text(rupiah(item.subtotal), style: const TextStyle(fontWeight: FontWeight.w800, color: kPrimaryDark)),
            Text('${rupiah(p.price)} × ${item.quantity}', style: const TextStyle(color: Colors.black45, fontSize: 11)),
          ]),
        ),
        Column(children: [
          Container(
            decoration: BoxDecoration(color: const Color(0xffF4EBFF), borderRadius: BorderRadius.circular(20)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              _stepBtn(Icons.remove, () => cart.decrement(p.id)),
              Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.w800)),
              _stepBtn(Icons.add, () => cart.increment(p.id)),
            ]),
          ),
          const SizedBox(height: 4),
          InkWell(
            onTap: () => cart.remove(p.id),
            child: const Padding(padding: EdgeInsets.all(4), child: Icon(Icons.delete_outline, size: 20, color: Colors.black38)),
          ),
        ]),
      ]),
    );
  }

  Widget _stepBtn(IconData icon, VoidCallback onTap) => InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(6), child: Icon(icon, size: 18, color: kPrimaryDark)),
      );
}
