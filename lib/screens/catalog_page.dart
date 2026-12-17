import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../services/auth_service.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/product_image.dart';
import '../widgets/state_views.dart';
import 'product_detail_page.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ProductProvider>();
    switch (prov.state) {
      case LoadState.loading:
        return const LoadingView(text: 'Memuat katalog...');
      case LoadState.error:
        return ErrorView(message: prov.error, onRetry: prov.load);
      case LoadState.empty:
        return const EmptyView(
          icon: Icons.inventory_2_outlined,
          title: 'Katalog masih kosong',
          subtitle: 'Produk belum tersedia. Silakan kembali lagi nanti.',
        );
      case LoadState.success:
        return _content(context, prov);
    }
  }

  Widget _content(BuildContext context, ProductProvider prov) {
    final list = prov.filtered;
    final cats = prov.categories;
    final user = AuthService.instance.currentUser;
    final name = (user?.displayName?.trim().isNotEmpty ?? false) ? user!.displayName! : (user?.email?.split('@').first ?? 'Sahabat');

    return RefreshIndicator(
      onRefresh: prov.load,
      child: CustomScrollView(physics: const AlwaysScrollableScrollPhysics(), slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(colors: [kPrimary, Color(0xffC08CF2)]),
                ),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Halo, $name!', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70)),
                      const SizedBox(height: 4),
                      const Text('Aksesoris kecil,\nkesan istimewa',
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, height: 1.25)),
                    ]),
                  ),
                  const SizedBox(width: 84, height: 84, child: ProductImage(kind: ArtKind.gift, radius: 42)),
                ]),
              ),
              const SizedBox(height: 14),
              TextField(
                decoration: inputDeco(null, hint: 'Cari aksesoris...', icon: Icons.search),
                onChanged: prov.setQuery,
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: cats.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => ChoiceChip(
                    label: Text(cats[i]),
                    selected: prov.category == cats[i],
                    selectedColor: const Color(0xffE3CFFA),
                    onSelected: (_) => prov.setCategory(cats[i]),
                  ),
                ),
              ),
            ]),
          ),
        ),
        if (list.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyView(icon: Icons.search_off, title: 'Produk tidak ditemukan', subtitle: 'Coba kata kunci atau kategori lain.'),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, childAspectRatio: .68, crossAxisSpacing: 12, mainAxisSpacing: 12),
              delegate: SliverChildBuilderDelegate((context, i) => _ProductCard(product: list[i]), childCount: list.length),
            ),
          ),
      ]),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final p = product;
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailPage(product: p))),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: SizedBox(
              width: double.infinity,
              child: ProductImage.named(name: p.name, category: p.category, imageUrl: p.imageUrl),
            ),
          ),
          const SizedBox(height: 8),
          Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, color: kInk)),
          Text(p.category, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black45, fontSize: 12)),
          const SizedBox(height: 2),
          Text(rupiah(p.price), style: const TextStyle(fontWeight: FontWeight.w800, color: kPrimaryDark)),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 38,
            child: FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(64, 38)),
              onPressed: () {
                context.read<CartProvider>().add(p);
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(seconds: 2),
                    content: Text('${p.name} masuk keranjang'),
                  ));
              },
              child: const Text('Tambah'),
            ),
          ),
        ]),
      ),
    );
  }
}
