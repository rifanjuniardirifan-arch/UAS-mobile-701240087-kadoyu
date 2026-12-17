import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';
import '../providers/product_provider.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/product_image.dart';
import '../widgets/state_views.dart';
import 'order_detail_page.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<OrderProvider>();
    switch (prov.state) {
      case LoadState.loading:
        return const LoadingView(text: 'Memuat riwayat...');
      case LoadState.error:
        return ErrorView(message: prov.error, onRetry: prov.reload);
      case LoadState.empty:
        return const EmptyView(
          icon: Icons.receipt_long_outlined,
          title: 'Belum ada transaksi',
          subtitle: 'Pesanan yang kamu buat akan muncul di sini',
        );
      case LoadState.success:
        final orders = prov.orders;
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          itemCount: orders.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final o = orders[i];
            final first = o.items.first;
            return GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailPage(orderId: o.id!))),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: kBorder)),
                child: Column(children: [
                  Row(children: [
                    Expanded(child: Text(o.code, style: const TextStyle(fontWeight: FontWeight.w800, color: kInk))),
                    StatusChip(o.status),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    SizedBox(width: 56, height: 56, child: ProductImage.named(name: first.name, category: first.category, imageUrl: first.imageUrl, radius: 14)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(o.items.map((e) => '${e.name} (${e.quantity})').join(', '),
                            maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text('${tanggal(o.createdAt)} • ${o.payment.label}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                      ]),
                    ),
                  ]),
                  const Divider(height: 20),
                  Row(children: [
                    Text('${o.itemCount} barang', style: const TextStyle(color: Colors.black54)),
                    const Spacer(),
                    Text(rupiah(o.total), style: const TextStyle(fontWeight: FontWeight.w800, color: kPrimaryDark)),
                    const Icon(Icons.chevron_right, color: Colors.black38),
                  ]),
                ]),
              ),
            );
          },
        );
    }
  }
}
