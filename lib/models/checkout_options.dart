import 'package:material_ui/material_ui.dart';

enum DeliveryOption {
  kirim('Dikirim ke alamat', 'Pesanan diantar ke alamat kamu', 10000, Icons.local_shipping_outlined),
  ambil('Ambil di tempat', 'Ambil sendiri, tanpa ongkos kirim', 0, Icons.storefront_outlined);

  const DeliveryOption(this.label, this.hint, this.fee, this.icon);
  final String label;
  final String hint;
  final int fee;
  final IconData icon;
}

enum PaymentMethod {
  transfer('Transfer Bank', 'Transfer manual ke rekening KADOYU', Icons.account_balance_outlined,
      'Detail rekening akan dikirim admin lewat WhatsApp setelah pesanan disetujui.'),
  qris('QRIS', 'Scan dari m-banking atau e-wallet apa pun', Icons.qr_code_2,
      'Kode QRIS akan dikirim admin lewat WhatsApp setelah pesanan disetujui.'),
  dana('DANA', 'Bayar lewat aplikasi DANA', Icons.account_balance_wallet_outlined,
      'Nomor tujuan DANA akan dikirim admin lewat WhatsApp setelah pesanan disetujui.'),
  gopay('GoPay', 'Bayar lewat aplikasi Gojek', Icons.account_balance_wallet_outlined,
      'Nomor tujuan GoPay akan dikirim admin lewat WhatsApp setelah pesanan disetujui.'),
  ovo('OVO', 'Bayar lewat aplikasi OVO', Icons.account_balance_wallet_outlined,
      'Nomor tujuan OVO akan dikirim admin lewat WhatsApp setelah pesanan disetujui.'),
  cod('Bayar di Tempat (COD)', 'Bayar tunai saat pesanan diterima', Icons.payments_outlined,
      'Siapkan uang pas saat pesanan diterima atau diambil.');

  const PaymentMethod(this.label, this.hint, this.icon, this.instruction);
  final String label;
  final String hint;
  final IconData icon;
  final String instruction;
}
