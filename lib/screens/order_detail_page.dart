import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/checkout_options.dart';
import '../models/order.dart';
import '../providers/order_provider.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/product_image.dart';

/// Detail transaksi. Menerima [orderId] lalu membaca data terbaru dari Provider.
/// Di sini tersedia Update (ubah status) dan Delete (hapus riwayat) dengan konfirmasi.
class OrderDetailPage extends StatelessWidget {
  final int orderId;
  final bool justOrdered;
  const OrderDetailPage({super.key, required this.orderId, this.justOrdered = false});

  Future<bool> _confirm(BuildContext context, String title, String content, String action) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Kembali')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(80, 42), backgroundColor: Colors.red.shade600),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _setStatus(BuildContext context, KadoyuOrder o, String status) async {
    final prov = context.read<OrderProvider>();
    if (status == statusBatal && !await _confirm(context, 'Batalkan pesanan?', 'Pesanan ${o.code} akan dibatalkan.', 'Batalkan')) return;
    await prov.setStatus(o, status);
  }

  Future<void> _delete(BuildContext context, KadoyuOrder o) async {
    final prov = context.read<OrderProvider>();
    final nav = Navigator.of(context);
    if (!await _confirm(context, 'Hapus riwayat?', 'Transaksi ${o.code} akan dihapus permanen.', 'Hapus')) return;
    await prov.remove(o);
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final o = context.watch<OrderProvider>().byId(orderId);
    if (o == null) {
      return Scaffold(appBar: AppBar(title: const Text('Detail Transaksi')), body: const Center(child: Text('Transaksi tidak ditemukan')));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Transaksi')),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        _header(context, o),
        SectionCard(title: 'Status pesanan', icon: Icons.local_shipping_outlined, child: _timeline(o)),
        SectionCard(
          title: 'Produk dipesan (${o.itemCount})',
          icon: Icons.shopping_bag_outlined,
          child: Column(children: [
            for (final i in o.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  SizedBox(width: 52, height: 52, child: ProductImage.named(name: i.name, category: i.category, imageUrl: i.imageUrl, radius: 12)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(i.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text('${rupiah(i.price)} × ${i.quantity}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                    ]),
                  ),
                  Text(rupiah(i.subtotal), style: const TextStyle(fontWeight: FontWeight.w700)),
                ]),
              ),
          ]),
        ),
        SectionCard(
          title: 'Rincian pembayaran',
          icon: Icons.receipt_long_outlined,
          child: Column(children: [
            MoneyRow('Subtotal', rupiah(o.subtotal)),
            MoneyRow('Ongkos kirim', o.shippingFee == 0 ? 'Gratis' : rupiah(o.shippingFee)),
            const Divider(height: 18),
            MoneyRow('Total', rupiah(o.total), bold: true),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xffF7F2FD), borderRadius: BorderRadius.circular(14)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(o.payment.icon, color: kPrimary),
                  const SizedBox(width: 10),
                  Text(o.payment.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 6),
                Text(o.payment.instruction, style: const TextStyle(fontSize: 12.5, color: Colors.black54, height: 1.35)),
              ]),
            ),
          ]),
        ),
        SectionCard(
          title: 'Info pemesan',
          icon: Icons.person_outline,
          child: Column(children: [
            _kv('Nama', o.customerName),
            _kv('WhatsApp', o.phone),
            _kv('Pengiriman', o.delivery.label),
            if (o.delivery == DeliveryOption.kirim) _kv('Alamat', o.address),
            if (o.note.isNotEmpty) _kv('Catatan', o.note),
          ]),
        ),
        if (o.status == statusMenunggu) ...[
          FilledButton.icon(
            onPressed: () => _setStatus(context, o, statusSelesai),
            icon: const Icon(Icons.task_alt),
            label: const Text('Tandai Pesanan Selesai'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _setStatus(context, o, statusBatal),
            icon: const Icon(Icons.cancel_outlined),
            label: const Text('Batalkan Pesanan'),
          ),
          const SizedBox(height: 10),
        ],
        TextButton.icon(
          onPressed: () => _delete(context, o),
          icon: Icon(Icons.delete_outline, color: Colors.red.shade600),
          label: Text('Hapus dari Riwayat', style: TextStyle(color: Colors.red.shade600)),
        ),
      ]),
    );
  }

  Widget _header(BuildContext context, KadoyuOrder o) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(colors: [kPrimary, Color(0xffC08CF2)]),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (justOrdered) ...[
            const Row(children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('Pesanan berhasil dibuat!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
            ]),
            const SizedBox(height: 12),
          ],
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Kode transaksi', style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text(o.code, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
              ]),
            ),
            IconButton(
              tooltip: 'Salin kode',
              icon: const Icon(Icons.copy_rounded, color: Colors.white),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: o.code));
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(const SnackBar(behavior: SnackBarBehavior.floating, content: Text('Kode transaksi disalin')));
              },
            ),
          ]),
          const SizedBox(height: 8),
          Text(tanggal(o.createdAt), style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: Text(rupiah(o.total), style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900))),
            StatusChip(o.status),
          ]),
        ]),
      );

  Widget _timeline(KadoyuOrder o) {
    if (o.status == statusBatal) {
      return const Row(children: [
        Icon(Icons.cancel, color: Color(0xffc62828)),
        SizedBox(width: 10),
        Expanded(child: Text('Pesanan ini sudah dibatalkan.')),
      ]);
    }
    const steps = [statusMenunggu, statusSelesai];
    final current = steps.indexOf(o.status);
    return Column(children: [
      for (var i = 0; i < steps.length; i++)
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Column(children: [
            Icon(i <= current ? Icons.check_circle : Icons.radio_button_unchecked, size: 22, color: i <= current ? kPrimary : Colors.black26),
            if (i < steps.length - 1) Container(width: 2, height: 22, color: i < current ? kPrimary : Colors.black12),
          ]),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              steps[i],
              style: TextStyle(fontWeight: i == current ? FontWeight.w800 : FontWeight.w500, color: i <= current ? kInk : Colors.black38),
            ),
          ),
        ]),
    ]);
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 90, child: Text(k, style: const TextStyle(color: Colors.black54))),
          Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );
}
