import 'package:material_ui/material_ui.dart';

const kPrimary = Color(0xff9b5de5);
const kPrimaryDark = Color(0xff6a3cb0);
const kBg = Color(0xffFBF8FF);
const kInk = Color(0xff2b1b45);
const kBorder = Color(0xffEDE3F8);

InputDecoration inputDeco(String? label, {IconData? icon, String? hint}) {
  OutlineInputBorder border([Color? c]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: c == null ? BorderSide.none : BorderSide(color: c, width: 1.5),
      );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: icon == null ? null : Icon(icon),
    filled: true,
    fillColor: const Color(0xffF7F2FD),
    border: border(),
    enabledBorder: border(),
    focusedBorder: border(kPrimary),
    errorBorder: border(Colors.red.shade300),
    focusedErrorBorder: border(Colors.red.shade400),
  );
}

class SectionCard extends StatelessWidget {
  final String? title;
  final IconData? icon;
  final Widget child;
  const SectionCard({super.key, this.title, this.icon, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(children: [
                if (icon != null) ...[Icon(icon, size: 20, color: kPrimary), const SizedBox(width: 8)],
                Text(title!, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kInk)),
              ]),
            ),
          child,
        ]),
      );
}

class MoneyRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const MoneyRow(this.label, this.value, {super.key, this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: bold ? 16 : 14,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      color: bold ? kPrimaryDark : Colors.black87,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [Expanded(child: Text(label, style: style)), Text(value, style: style)]),
    );
  }
}

class OptionTile extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? trailing;
  final VoidCallback onTap;
  const OptionTile({
    super.key,
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selected ? const Color(0xffF4EBFF) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: selected ? kPrimary : kBorder, width: selected ? 1.6 : 1),
            ),
            child: Row(children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: selected ? kPrimary : const Color(0xffF1E9FB),
                child: Icon(icon, size: 20, color: selected ? Colors.white : kPrimary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: kInk)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                ]),
              ),
              if (trailing != null) Text(trailing!, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              Icon(selected ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: selected ? kPrimary : Colors.black26),
            ]),
          ),
        ),
      );
}

Color statusColor(String s) {
  switch (s) {
    case 'Selesai':
      return const Color(0xff2e7d32);
    case 'Dibatalkan':
      return const Color(0xffc62828);
    default:
      return const Color(0xffe65100);
  }
}

String statusLabel(String s) => s;

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withAlpha(110)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.circle, size: 8, color: c),
        const SizedBox(width: 6),
        Text(statusLabel(status), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c)),
      ]),
    );
  }
}
