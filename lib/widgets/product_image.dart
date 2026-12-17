import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Gambar produk digambar langsung dengan CustomPainter, jadi tidak butuh
/// file aset. Gambar dipilih otomatis dari nama/kategori produk.
enum ArtKind { bracelet, necklace, hairclip, ring, earrings, gift }

ArtKind artFor(String name, String category) {
  final t = '$name $category'.toLowerCase();
  if (t.contains('gelang')) return ArtKind.bracelet;
  if (t.contains('kalung')) return ArtKind.necklace;
  if (t.contains('jepit') || t.contains('rambut') || t.contains('bando')) return ArtKind.hairclip;
  if (t.contains('cincin')) return ArtKind.ring;
  if (t.contains('anting')) return ArtKind.earrings;
  return ArtKind.gift;
}

const _backgrounds = <ArtKind, List<Color>>{
  ArtKind.bracelet: [Color(0xffFFE3EE), Color(0xffFFF4F8)],
  ArtKind.necklace: [Color(0xffEADDFB), Color(0xffF8F3FF)],
  ArtKind.hairclip: [Color(0xffFFE9D6), Color(0xffFFF7EF)],
  ArtKind.ring: [Color(0xffD9F2EA), Color(0xffF1FBF7)],
  ArtKind.earrings: [Color(0xffDCEBFF), Color(0xffF3F8FF)],
  ArtKind.gift: [Color(0xffE8D7FB), Color(0xffF9F3FF)],
};

class ProductImage extends StatelessWidget {
  final ArtKind kind;
  final double radius;
  final String imageUrl;
  const ProductImage({super.key, required this.kind, this.radius = 16, this.imageUrl = ''});
  ProductImage.named({
    super.key,
    required String name,
    required String category,
    this.radius = 16,
    this.imageUrl = '',
  }) : kind = artFor(name, category);

  @override
  Widget build(BuildContext context) {
    final art = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _backgrounds[kind]!,
        ),
      ),
      child: CustomPaint(painter: _ArtPainter(kind), child: const SizedBox.expand()),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: imageUrl.isEmpty
          ? art
          : Image.network(
              imageUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, _, _) => art,
              loadingBuilder: (_, child, progress) => progress == null ? child : art,
            ),
    );
  }
}

const _gold = Color(0xffD4AF37);

class _ArtPainter extends CustomPainter {
  final ArtKind kind;
  const _ArtPainter(this.kind);

  @override
  bool shouldRepaint(_ArtPainter old) => old.kind != kind;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    canvas.save();
    canvas.translate((size.width - s) / 2, (size.height - s) / 2);
    switch (kind) {
      case ArtKind.bracelet:
        _bracelet(canvas, s);
        break;
      case ArtKind.necklace:
        _necklace(canvas, s);
        break;
      case ArtKind.hairclip:
        _hairclip(canvas, s);
        break;
      case ArtKind.ring:
        _ring(canvas, s);
        break;
      case ArtKind.earrings:
        _earrings(canvas, s);
        break;
      case ArtKind.gift:
        _gift(canvas, s);
        break;
    }
    canvas.restore();
  }

  Paint _fill(Color c) => Paint()..color = c;
  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round;

  // Gelang Daisy: tali dengan bunga daisy putih berinti kuning.
  void _bracelet(Canvas canvas, double s) {
    final c = Offset(s / 2, s / 2);
    final r = s * .3;
    canvas.drawCircle(c + Offset(0, s * .02), r,
        _stroke(const Color(0x22000000), s * .03)..maskFilter = MaskFilter.blur(BlurStyle.normal, s * .02));
    canvas.drawCircle(c, r, _stroke(const Color(0xffC8A27A), s * .02));
    const n = 8;
    for (var i = 0; i < n; i++) {
      final a = i * 2 * math.pi / n - math.pi / 2;
      _daisy(canvas, c + Offset(math.cos(a), math.sin(a)) * r, s * .075);
      final b = a + math.pi / n;
      canvas.drawCircle(c + Offset(math.cos(b), math.sin(b)) * r, s * .02, _fill(const Color(0xffF48FB1)));
    }
  }

  void _daisy(Canvas canvas, Offset p, double r) {
    final edge = _stroke(const Color(0xffF3C6DC), r * .07);
    canvas.save();
    canvas.translate(p.dx, p.dy);
    for (var k = 0; k < 8; k++) {
      canvas.save();
      canvas.rotate(k * math.pi / 4);
      final rect = Rect.fromCenter(center: Offset(0, -r * .58), width: r * .62, height: r * .95);
      canvas.drawOval(rect, _fill(Colors.white));
      canvas.drawOval(rect, edge);
      canvas.restore();
    }
    canvas.drawCircle(Offset.zero, r * .34, _fill(const Color(0xffFFC93C)));
    canvas.drawCircle(Offset(-r * .08, -r * .08), r * .1, _fill(const Color(0x88FFFFFF)));
    canvas.restore();
  }

  // Kalung Minimalis: rantai emas tipis dengan liontin bulat.
  void _necklace(Canvas canvas, double s) {
    final path = Path()
      ..moveTo(s * .16, s * .16)
      ..quadraticBezierTo(s * .5, s * .9, s * .84, s * .16);
    final link = _stroke(_gold, s * .011);
    final metric = path.computeMetrics().first;
    for (var d = 0.0; d <= metric.length; d += s * .028) {
      final t = metric.getTangentForOffset(d)!;
      canvas.save();
      canvas.translate(t.position.dx, t.position.dy);
      canvas.rotate(-t.angle);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: s * .036, height: s * .02), link);
      canvas.restore();
    }
    final mid = metric.getTangentForOffset(metric.length / 2)!.position;
    canvas.drawCircle(mid, s * .016, _stroke(_gold, s * .008));
    final p = mid + Offset(0, s * .075);
    canvas.drawCircle(p + Offset(0, s * .01), s * .058, _fill(const Color(0x22000000)));
    canvas.drawCircle(
      p,
      s * .058,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.3, -.4),
          colors: [Color(0xffFFF1B8), _gold, Color(0xffA9831B)],
          stops: [0, .55, 1],
        ).createShader(Rect.fromCircle(center: p, radius: s * .058)),
    );
    canvas.drawCircle(p, s * .035, _stroke(const Color(0x66FFFFFF), s * .006));
  }

  // Jepit Mutiara: jepit emas dengan deretan mutiara.
  void _hairclip(Canvas canvas, double s) {
    canvas.save();
    canvas.translate(s / 2, s / 2);
    canvas.rotate(-.18);
    final bar = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: s * .7, height: s * .1), Radius.circular(s * .05));
    canvas.drawRRect(bar.shift(Offset(0, s * .02)), _fill(const Color(0x25000000)));
    canvas.drawRRect(
      bar,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xffEBD08F), Color(0xffC9A24D)],
        ).createShader(bar.outerRect),
    );
    for (final x in const [-.26, .26]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(s * x, s * .085), width: s * .035, height: s * .09), Radius.circular(s * .015)),
        _fill(const Color(0xffC9A24D)),
      );
    }
    const xs = [-.22, -.11, 0.0, .11, .22];
    const rs = [.045, .06, .075, .06, .045];
    for (var i = 0; i < xs.length; i++) {
      _pearl(canvas, Offset(s * xs[i], -s * .01), s * rs[i]);
    }
    canvas.restore();
  }

  void _pearl(Canvas canvas, Offset p, double r) {
    canvas.drawCircle(p + Offset(0, r * .15), r, _fill(const Color(0x30000000)));
    canvas.drawCircle(
      p,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.35, -.4),
          colors: [Color(0xffFFFFFF), Color(0xffF1EAF3), Color(0xffCFC3D6)],
          stops: [0, .55, 1],
        ).createShader(Rect.fromCircle(center: p, radius: r)),
    );
    canvas.drawCircle(p + Offset(-r * .35, -r * .4), r * .2, _fill(const Color(0xccFFFFFF)));
  }

  void _ring(Canvas canvas, double s) {
    canvas.drawCircle(Offset(s / 2, s * .6), s * .2, _stroke(_gold, s * .06));
    canvas.drawCircle(Offset(s / 2, s * .6), s * .2, _stroke(const Color(0x55FFFFFF), s * .012));
    final t = Offset(s / 2, s * .34);
    final gem = Path()
      ..moveTo(t.dx, t.dy - s * .1)
      ..lineTo(t.dx + s * .09, t.dy - s * .02)
      ..lineTo(t.dx, t.dy + s * .07)
      ..lineTo(t.dx - s * .09, t.dy - s * .02)
      ..close();
    canvas.drawPath(gem, _fill(const Color(0xff9AD5FF)));
    final facet = _stroke(Colors.white, s * .007);
    canvas.drawPath(gem, facet);
    canvas.drawLine(Offset(t.dx - s * .09, t.dy - s * .02), Offset(t.dx + s * .09, t.dy - s * .02), facet);
    canvas.drawLine(Offset(t.dx - s * .03, t.dy - s * .02), Offset(t.dx, t.dy - s * .1), facet);
    canvas.drawLine(Offset(t.dx + s * .03, t.dy - s * .02), Offset(t.dx, t.dy - s * .1), facet);
  }

  void _earrings(Canvas canvas, double s) {
    for (final dx in const [-.18, .18]) {
      final x = s / 2 + s * dx;
      canvas.drawCircle(Offset(x, s * .26), s * .028, _fill(_gold));
      canvas.drawLine(Offset(x, s * .29), Offset(x, s * .44), _stroke(_gold, s * .01));
      final drop = Path()
        ..moveTo(x, s * .44)
        ..cubicTo(x + s * .13, s * .6, x + s * .08, s * .75, x, s * .75)
        ..cubicTo(x - s * .08, s * .75, x - s * .13, s * .6, x, s * .44);
      canvas.drawPath(drop, _fill(const Color(0xffF8BBD0)));
      canvas.drawPath(drop, _stroke(_gold, s * .01));
      canvas.drawCircle(Offset(x - s * .025, s * .58), s * .012, _fill(const Color(0xaaFFFFFF)));
    }
  }

  void _gift(Canvas canvas, double s) {
    final box = RRect.fromRectAndRadius(Rect.fromLTWH(s * .2, s * .42, s * .6, s * .4), Radius.circular(s * .04));
    canvas.drawRRect(box.shift(Offset(0, s * .02)), _fill(const Color(0x25000000)));
    canvas.drawRRect(box, _fill(const Color(0xff9b5de5)));
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(s * .16, s * .34, s * .68, s * .14), Radius.circular(s * .03)),
        _fill(const Color(0xffB57FF0)));
    canvas.drawRect(Rect.fromLTWH(s * .46, s * .34, s * .08, s * .48), _fill(const Color(0xffFFD166)));
    canvas.save();
    canvas.translate(s * .5, s * .32);
    for (final sign in const [-1.0, 1.0]) {
      canvas.save();
      canvas.rotate(sign * .5);
      final loop = Rect.fromCenter(center: Offset(sign * s * .09, 0), width: s * .17, height: s * .1);
      canvas.drawOval(loop, _fill(const Color(0xffFFD166)));
      canvas.drawOval(loop, _stroke(const Color(0xffE0A93B), s * .008));
      canvas.restore();
    }
    canvas.drawCircle(Offset.zero, s * .04, _fill(const Color(0xffFFC247)));
    canvas.restore();
  }
}
