import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/product_image.dart';

/// Menerima data [Product] dari halaman katalog lewat constructor.
class ProductDetailPage extends StatelessWidget {
  final Product product;
  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final p = product;
    final count = context.watch<CartProvider>().totalQuantity;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          IconButton(
            tooltip: 'Ke keranjang',
            icon: Badge(isLabelVisible: count > 0, label: Text('$count'), child: const Icon(Icons.shopping_cart_outlined)),
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        AspectRatio(
          aspectRatio: 1.2,
          child: ProductImage.named(name: p.name, category: p.category, imageUrl: p.imageUrl, radius: 24),
        ),
        const SizedBox(height: 18),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xffF4EBFF), borderRadius: BorderRadius.circular(20)),
            child: Text(p.category, style: const TextStyle(fontSize: 12, color: kPrimaryDark, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 8),
        Text(p.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kInk)),
        const SizedBox(height: 4),
        Text(rupiah(p.price), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kPrimaryDark)),
        const SizedBox(height: 14),
        const Text('Deskripsi', style: TextStyle(fontWeight: FontWeight.w700, color: kInk)),
        const SizedBox(height: 4),
        Text(p.description.isEmpty ? 'Belum ada deskripsi.' : p.description, style: const TextStyle(height: 1.45, color: Colors.black87)),
      ]),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: kBorder))),
        child: FilledButton.icon(
          onPressed: () {
            context.read<CartProvider>().add(p);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(behavior: SnackBarBehavior.floating, content: Text('${p.name} masuk keranjang')));
          },
          icon: const Icon(Icons.add_shopping_cart),
          label: const Text('Tambah ke Keranjang'),
        ),
      ),
    );
  }
}
