import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/checkout_options.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../services/auth_service.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/product_image.dart';
import 'package:flutter/foundation.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _note = TextEditingController();
  DeliveryOption _delivery = DeliveryOption.kirim;
  PaymentMethod _payment = PaymentMethod.transfer;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: AuthService.instance.currentUser?.displayName ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    final cart = context.read<CartProvider>();
    final orders = context.read<OrderProvider>();
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final order = await orders.create(
        userId: AuthService.instance.currentUser?.uid ?? '',
        items: cart.items,
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        address: _delivery == DeliveryOption.kirim ? _address.text.trim() : '',
        note: _note.text.trim(),
        delivery: _delivery,
        payment: _payment,
      );
      cart.clear();
      nav.pop(order);
    } catch (_) {
      messenger.showSnackBar(const SnackBar(behavior: SnackBarBehavior.floating, content: Text('Gagal menyimpan pesanan. Coba lagi.')));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final items = cart.items;
    final total = cart.subtotal + _delivery.fee;
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
          SectionCard(
            title: 'Pesanan kamu',
            icon: Icons.shopping_bag_outlined,
            child: Column(children: [
              for (final l in items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(children: [
                    SizedBox(width: 46, height: 46, child: ProductImage.named(name: l.product.name, category: l.product.category, imageUrl: l.product.imageUrl, radius: 12)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l.product.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text('${rupiah(l.product.price)} × ${l.quantity}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                      ]),
                    ),
                    Text(rupiah(l.subtotal), style: const TextStyle(fontWeight: FontWeight.w700)),
                  ]),
                ),
            ]),
          ),
          SectionCard(
            title: 'Data pemesan',
            icon: Icons.person_outline,
            child: Column(children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: inputDeco('Nama pemesan', icon: Icons.badge_outlined),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama pemesan wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: inputDeco('Nomor HP / WhatsApp', icon: Icons.phone_outlined, hint: '08xxxxxxxxxx'),
                validator: (v) {
                  final s = (v ?? '').trim();
                  if (s.isEmpty) return 'Nomor HP wajib diisi';
                  if (!RegExp(r'^(08|\+?628)[0-9]{7,12}$').hasMatch(s)) return 'Gunakan angka, format 08xx atau +628xx (9-14 digit)';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _note,
                maxLines: 2,
                decoration: inputDeco('Catatan (opsional)', icon: Icons.edit_note, hint: 'Contoh: bungkus kado, kartu ucapan'),
              ),
            ]),
          ),
          SectionCard(
            title: 'Metode pengiriman',
            icon: Icons.local_shipping_outlined,
            child: Column(children: [
              for (final d in DeliveryOption.values)
                OptionTile(
                  selected: _delivery == d,
                  icon: d.icon,
                  title: d.label,
                  subtitle: d.hint,
                  trailing: d.fee == 0 ? 'Gratis' : rupiah(d.fee),
                  onTap: () => setState(() => _delivery = d),
                ),
              if (_delivery == DeliveryOption.kirim) ...[
                const SizedBox(height: 4),
                TextFormField(
                  controller: _address,
                  maxLines: 3,
                  decoration: inputDeco('Alamat lengkap', icon: Icons.location_on_outlined, hint: 'Jalan, RT/RW, kelurahan, kota'),
                  validator: (v) => (v == null || v.trim().length < 8) ? 'Alamat lengkap wajib diisi (min. 8 karakter)' : null,
                ),
              ] else
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text('Lokasi pengambilan akan dikonfirmasi lewat WhatsApp.', style: TextStyle(fontSize: 12, color: Colors.black54)),
                ),
            ]),
          ),
          SectionCard(
            title: 'Metode pembayaran',
            icon: Icons.payment_outlined,
            child: Column(children: [
              for (final m in PaymentMethod.values)
                OptionTile(selected: _payment == m, icon: m.icon, title: m.label, subtitle: m.hint, onTap: () => setState(() => _payment = m)),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xffFFF8E1), borderRadius: BorderRadius.circular(12)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.info_outline, size: 18, color: Color(0xffB26A00)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_payment.instruction, style: const TextStyle(fontSize: 12.5, height: 1.35))),
                ]),
              ),
            ]),
          ),
          SectionCard(
            title: 'Rincian pembayaran',
            icon: Icons.receipt_long_outlined,
            child: Column(children: [
              MoneyRow('Subtotal (${cart.totalQuantity} barang)', rupiah(cart.subtotal)),
              MoneyRow('Ongkos kirim', _delivery.fee == 0 ? 'Gratis' : rupiah(_delivery.fee)),
              const Divider(height: 18),
              MoneyRow('Total bayar', rupiah(total), bold: true),
            ]),
          ),
        ]),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: kBorder))),
        child: Row(children: [
          Expanded(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Total bayar', style: TextStyle(fontSize: 12, color: Colors.black54)),
              Text(rupiah(total), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kPrimaryDark)),
            ]),
          ),
          FilledButton.icon(
            onPressed: _saving ? null : _submit,
            icon: _saving
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
                : const Icon(Icons.check_circle_outline),
            label: const Text('Buat Pesanan'),
          ),
        ]),
      ),
    );
  }
}
