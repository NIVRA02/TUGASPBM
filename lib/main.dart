import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

void main() => runApp(const MyApp());

const _bg       = Color(0xFF020B18);
const _surface  = Color(0xFF061428);
const _card     = Color(0xFF0A1F35);
const _neon     = Color(0xFF00D4FF);
const _cyan     = Color(0xFF00FFEE);
const _green    = Color(0xFF00FF88);
const _red      = Color(0xFFFF3366);
const _textSec  = Color(0xFF7EC8E3);

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'NEXUS // PBM',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _bg,
      fontFamily: 'Courier',
      colorScheme: const ColorScheme.dark(primary: _neon, surface: _surface),
    ),
    home: const HalamanLogin(),
  );
}

class Product {
  final int id;
  final String name, description;
  final int price;

  Product({required this.id, required this.name, required this.description, required this.price});

  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: j['id'],
    name: j['name'],
    description: j['description'] ?? '-',
    price: double.parse(j['price'].toString()).toInt(),
  );

  String get priceFormatted {
    final s = price.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp ${buf.toString()}';
  }
}

class _NeonCard extends StatelessWidget {
  final Widget child;
  final Color glow;
  const _NeonCard({required this.child, this.glow = _neon});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: _card,
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: glow.withOpacity(.45)),
      boxShadow: [BoxShadow(color: glow.withOpacity(.12), blurRadius: 24, spreadRadius: 2)],
    ),
    child: child,
  );
}

class _NeonField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final bool obscure;
  const _NeonField({required this.ctrl, required this.label, required this.icon, this.obscure = false});
  @override
  Widget build(BuildContext context) => TextField(
    controller: ctrl,
    obscureText: obscure,
    style: const TextStyle(color: _cyan, fontSize: 14, letterSpacing: 2),
    cursorColor: _neon,
    decoration: InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _textSec, fontSize: 12, letterSpacing: 2),
      prefixIcon: Icon(icon, color: _neon, size: 18),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: _neon),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: _cyan, width: 1.5),
      ),
      filled: true,
      fillColor: _surface,
    ),
  );
}

void _snack(BuildContext ctx, String msg, Color color) =>
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontFamily: 'Courier', letterSpacing: 2)),
      backgroundColor: _card,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: BorderSide(color: color),
      ),
    ));

class HalamanLogin extends StatefulWidget {
  const HalamanLogin({super.key});
  @override
  State<HalamanLogin> createState() => _HalamanLoginState();
}

class _HalamanLoginState extends State<HalamanLogin> with SingleTickerProviderStateMixin {
  final _nimCtrl  = TextEditingController();
  final _passCtrl = TextEditingController();
  final _storage  = const FlutterSecureStorage();
  bool _loading   = false;

  late final AnimationController _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..forward();
  late final Animation<double>   _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
  late final Animation<Offset>   _slide = Tween(begin: const Offset(0, .25), end: Offset.zero)
      .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));

  @override
  void dispose() { _anim.dispose(); super.dispose(); }

  Future<void> _login() async {
    if (_nimCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      _snack(context, 'MISSING CREDENTIALS', _red);
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await http.post(
        Uri.parse('https://task.itprojects.web.id/api/auth/login'),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({'username': _nimCtrl.text, 'password': _passCtrl.text}),
      );
      if (!mounted) return;
      if (res.statusCode == 200) {
        await _storage.write(key: 'jwt_token', value: jsonDecode(res.body)['data']['token']);
        _snack(context, 'ACCESS GRANTED', _green);
        Navigator.pushReplacement(context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 500),
              pageBuilder: (_, __, ___) => const HalamanKatalog(),
              transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
            ));
      } else {
        _snack(context, 'ACCESS DENIED', _red);
      }
    } catch (e) {
      if (mounted) _snack(context, 'SYSTEM ERR: $e', _red);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(children: [
      Positioned.fill(child: CustomPaint(painter: _GridPainter())),
      Positioned(top: -80, left: 0, right: 0,
          child: Container(height: 260,
              decoration: BoxDecoration(gradient: RadialGradient(
                  colors: [_neon.withOpacity(.1), Colors.transparent])))),
      Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: FadeTransition(opacity: _fade, child: SlideTransition(position: _slide,
          child: Column(children: [
            const Icon(Icons.fingerprint, size: 60, color: _neon),
            const SizedBox(height: 8),
            ShaderMask(
              shaderCallback: (b) => const LinearGradient(colors: [_neon, _cyan]).createShader(b),
              child: const Text('SELAMAT DATANG', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 12)),
            ),
            const Text('masukan nim dan paswword', style: TextStyle(color: _textSec, fontSize: 10, letterSpacing: 3)),
            const SizedBox(height: 36),
            _NeonCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('> MASUKAN DATA', style: TextStyle(color: _cyan, fontWeight: FontWeight.bold, letterSpacing: 3)),
              const SizedBox(height: 20),
              _NeonField(ctrl: _nimCtrl, label: 'USERNAME (NIM)', icon: Icons.person_outline),
              const SizedBox(height: 14),
              _NeonField(ctrl: _passCtrl, label: 'PASSWORD', icon: Icons.lock_outline, obscure: true),
              const SizedBox(height: 22),
              SizedBox(width: double.infinity, height: 50,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF0066FF), _neon]),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [BoxShadow(color: _neon.withOpacity(.35), blurRadius: 18)],
                  ),
                  child: ElevatedButton(
                    onPressed: _loading ? null : _login,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
                    child: _loading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('LOGIN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 4, fontSize: 14)),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(children: [
                Container(width: 6, height: 6, decoration: const BoxDecoration(color: _green, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                const Text('SECURE CONNECTION', style: TextStyle(color: _textSec, fontSize: 10, letterSpacing: 2)),
              ]),
            ])),
          ]),
        )),
      )),
    ]),
  );
}

class HalamanKatalog extends StatefulWidget {
  const HalamanKatalog({super.key});
  @override
  State<HalamanKatalog> createState() => _HalamanKatalogState();
}

class _HalamanKatalogState extends State<HalamanKatalog> {
  final _storage = const FlutterSecureStorage();

  Future<List<Product>> _fetch() async {
    final token = await _storage.read(key: 'jwt_token');
    final res = await http.get(
      Uri.parse('https://task.itprojects.web.id/api/products'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      final list = body['data']['products'] as List? ?? [];
      return list.map((j) => Product.fromJson(j)).toList();
    }
    throw Exception('HTTP CODE: ${res.statusCode}');
  }

  Future<void> _logout() async {
    await _storage.delete(key: 'jwt_token');
    if (mounted) Navigator.pushReplacement(context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, __, ___) => const HalamanLogin(),
          transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
        ));
  }

  Widget _badge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(border: Border.all(color: color.withOpacity(.5)), borderRadius: BorderRadius.circular(2), color: color.withOpacity(.1)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 5),
      Text(text, style: TextStyle(color: color, fontSize: 10, letterSpacing: 2)),
    ]),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(children: [
      Positioned.fill(child: CustomPaint(painter: _GridPainter())),
      SafeArea(child: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: _surface,
            border: const Border(bottom: BorderSide(color: _neon)),
            boxShadow: [BoxShadow(color: _neon.withOpacity(.18), blurRadius: 12)],
          ),
          child: Row(children: [
            ShaderMask(
              shaderCallback: (b) => const LinearGradient(colors: [_neon, _cyan]).createShader(b),
              child: const Text('product tersedia', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold, letterSpacing: 4)),
            ),
            const Spacer(),
            _badge('ONLINE', _green),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _logout,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(border: Border.all(color: _red.withOpacity(.5)), borderRadius: BorderRadius.circular(4), color: _red.withOpacity(.1)),
                child: const Icon(Icons.power_settings_new, color: _red, size: 17),
              ),
            ),
          ]),
        ),
        Expanded(child: FutureBuilder<List<Product>>(
          future: _fetch(),
          builder: (ctx, snap) {
            if (snap.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator(color: _neon, strokeWidth: 1.5));
            if (snap.hasError)
              return Center(child: Padding(padding: const EdgeInsets.all(28),
                  child: _NeonCard(glow: _red,
                      child: Text('FETCH ERR: ${snap.error}', style: const TextStyle(color: _red, fontSize: 12)))));
            final products = snap.data!;
            if (products.isEmpty)
              return const Center(child: Text('NO DATA FOUND', style: TextStyle(color: _textSec, letterSpacing: 4)));
            return Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                child: Row(children: [
                  const Text('> KATALOG_DRAFT', style: TextStyle(color: _neon, fontSize: 11, letterSpacing: 2)),
                  const Spacer(),
                  Text('${products.length} RECORDS', style: const TextStyle(color: _textSec, fontSize: 10, letterSpacing: 1)),
                ]),
              ),
              Expanded(child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                itemCount: products.length,
                itemBuilder: (_, i) => _ProductTile(product: products[i], index: i),
              )),
            ]);
          },
        )),
      ])),
    ]),
  );
}

class _ProductTile extends StatelessWidget {
  final Product product;
  final int index;
  const _ProductTile({required this.product, required this.index});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 350 + index * 70),
    curve: Curves.easeOutCubic,
    builder: (_, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: child)),
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: _neon.withOpacity(.28)),
        boxShadow: [BoxShadow(color: _neon.withOpacity(.06), blurRadius: 10)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              border: Border.all(color: _neon.withOpacity(.5)),
              borderRadius: BorderRadius.circular(4),
              color: _neon.withOpacity(.07),
            ),
            alignment: Alignment.center,
            child: Text('${product.id}'.padLeft(2, '0'), style: const TextStyle(color: _neon, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product.name.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Color(0xFFE0F7FF))),
            const SizedBox(height: 3),
            Text(product.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _textSec, fontSize: 11)),
          ])),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: _green.withOpacity(.4)),
              borderRadius: BorderRadius.circular(2),
              color: _green.withOpacity(.08),
            ),
            child: Text(product.priceFormatted, style: const TextStyle(color: _green, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
    ),
  );
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFF0A2540)..strokeWidth = .5;
    const s = 40.0;
    for (double x = 0; x < size.width; x += s)
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    for (double y = 0; y < size.height; y += s)
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
  }
  @override
  bool shouldRepaint(_) => false;
}