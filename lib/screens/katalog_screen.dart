import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/product.dart';
import '../widgets/neon_components.dart';
import 'login_screen.dart';
import 'tambah_produk_screen.dart';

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
    throw Exception('KODE HTTP: ${res.statusCode}');
  }


  Future<void> _hapusProduk(int id, String nama) async {

    bool konfirmasi = await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: BorderSide(color: red.withOpacity(0.5)),
          ),
          title: const Text('! PERINGATAN SISTEM !', style: TextStyle(color: red, fontWeight: FontWeight.bold, fontFamily: 'Courier', letterSpacing: 2)),
          content: Text('Jalankan protokol penghapusan untuk rekaman:\n> $nama ?', style: const TextStyle(color: textSec, fontFamily: 'Courier')),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('BATAL', style: TextStyle(color: cyan, fontFamily: 'Courier'))
            ),
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: red.withOpacity(0.2),
                    side: const BorderSide(color: red),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('EKSEKUSI', style: TextStyle(color: red, fontWeight: FontWeight.bold, fontFamily: 'Courier'))
            ),
          ],
        )
    ) ?? false;


    if (!konfirmasi) return;


    try {
      final token = await _storage.read(key: 'jwt_token');
      final res = await http.delete(
        Uri.parse('https://task.itprojects.web.id/api/products/$id'),
        headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
      );

      if (!mounted) return;

      if (res.statusCode == 200 || res.statusCode == 204) {
        showNeonSnack(context, 'SYS: DATA BERHASIL DIHAPUS', green);
        setState(() {});
      } else {
        showNeonSnack(context, 'ERROR: SERVER MENOLAK (${res.statusCode})', red);
      }
    } catch (e) {
      if (mounted) showNeonSnack(context, 'SISTEM ERROR: $e', red);
    }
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
    floatingActionButton: Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: neon.withOpacity(.4), blurRadius: 15, spreadRadius: 2)],
      ),
      child: FloatingActionButton(
        backgroundColor: surface,
        shape: const CircleBorder(side: BorderSide(color: neon)),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const HalamanTambahProduk()),
          );
          if (result == true) {
            setState(() {});
          }
        },
        child: const Icon(Icons.add, color: cyan),
      ),
    ),
    body: Stack(children: [
      Positioned.fill(child: CustomPaint(painter: GridPainter())),
      SafeArea(child: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: surface,
            border: const Border(bottom: BorderSide(color: neon)),
            boxShadow: [BoxShadow(color: neon.withOpacity(.18), blurRadius: 12)],
          ),
          child: Row(children: [
            ShaderMask(
              shaderCallback: (b) => const LinearGradient(colors: [neon, cyan]).createShader(b),
              child: const Text('PRODUK TERSEDIA', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold, letterSpacing: 4)),
            ),
            const Spacer(),
            _badge('ONLINE', green),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _logout,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(border: Border.all(color: red.withOpacity(.5)), borderRadius: BorderRadius.circular(4), color: red.withOpacity(.1)),
                child: const Icon(Icons.power_settings_new, color: red, size: 17),
              ),
            ),
          ]),
        ),
        Expanded(child: FutureBuilder<List<Product>>(
          future: _fetch(),
          builder: (ctx, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: neon, strokeWidth: 1.5));
            }
            if (snap.hasError) {
              return Center(child: Padding(padding: const EdgeInsets.all(28),
                  child: NeonCard(glow: red,
                      child: Text('GAGAL MENGAMBIL: ${snap.error}', style: const TextStyle(color: red, fontSize: 12)))));
            }
            final products = snap.data!;
            if (products.isEmpty) {
              return const Center(child: Text('TIDAK ADA DATA', style: TextStyle(color: textSec, letterSpacing: 4)));
            }
            return Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                child: Row(children: [
                  const Text('> KATALOG_DRAFT', style: TextStyle(color: neon, fontSize: 11, letterSpacing: 2)),
                  const Spacer(),
                  Text('${products.length} DATA', style: const TextStyle(color: textSec, fontSize: 10, letterSpacing: 1)),
                ]),
              ),
              Expanded(child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                itemCount: products.length,
                itemBuilder: (_, i) => _ProductTile(
                  product: products[i],
                  index: i,

                  onDelete: () => _hapusProduk(products[i].id, products[i].name),
                ),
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
  final VoidCallback onDelete;

  const _ProductTile({required this.product, required this.index, required this.onDelete});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 350 + index * 70),
    curve: Curves.easeOutCubic,
    builder: (_, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: child)),
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: neon.withOpacity(.28)),
        boxShadow: [BoxShadow(color: neon.withOpacity(.06), blurRadius: 10)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              border: Border.all(color: neon.withOpacity(.5)),
              borderRadius: BorderRadius.circular(4),
              color: neon.withOpacity(.07),
            ),
            alignment: Alignment.center,
            child: Text('${product.id}'.padLeft(2, '0'), style: const TextStyle(color: neon, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product.name.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Color(0xFFE0F7FF))),
            const SizedBox(height: 3),
            Text(product.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: textSec, fontSize: 11)),
          ])),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: green.withOpacity(.4)),
              borderRadius: BorderRadius.circular(2),
              color: green.withOpacity(.08),
            ),
            child: Text(product.priceFormatted, style: const TextStyle(color: green, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),

          GestureDetector(
            onTap: onDelete,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                border: Border.all(color: red.withOpacity(.5)),
                borderRadius: BorderRadius.circular(4),
                color: red.withOpacity(.1),
              ),
              child: const Icon(Icons.delete_outline, color: red, size: 18),
            ),
          )
        ]),
      ),
    ),
  );
}