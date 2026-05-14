import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../widgets/neon_components.dart';

class HalamanTambahProduk extends StatefulWidget {
  const HalamanTambahProduk({super.key});

  @override
  State<HalamanTambahProduk> createState() => _HalamanTambahProdukState();
}

class _HalamanTambahProdukState extends State<HalamanTambahProduk> {
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _storage = const FlutterSecureStorage();
  bool _loading = false;

  Future<void> _simpanProduk() async {
    // Validasi kosong
    if (_nameCtrl.text.isEmpty || _priceCtrl.text.isEmpty || _descCtrl.text.isEmpty) {
      showNeonSnack(context, 'ERR: FORM INCOMPLETE', red);
      return;
    }

    setState(() => _loading = true);
    try {
      final token = await _storage.read(key: 'jwt_token');
      final url = Uri.parse('https://task.itprojects.web.id/api/products');

      final res = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'name': _nameCtrl.text,
          'price': int.tryParse(_priceCtrl.text) ?? 0, // Konversi ke angka
          'description': _descCtrl.text,
        }),
      );

      if (!mounted) return;

      // Jika berhasil (201 Created atau 200 OK)
      if (res.statusCode == 201 || res.statusCode == 200) {
        showNeonSnack(context, 'SYS: RECORD ADDED SUCCESSFULLY', green);
        // Kembali ke halaman sebelumnya dan bawa sinyal "true" (sukses)
        Navigator.pop(context, true);
      } else {
        showNeonSnack(context, 'ERR: SERVER REJECTED (${res.statusCode})', red);
      }
    } catch (e) {
      if (mounted) showNeonSnack(context, 'SYS ERR: $e', red);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: surface,
      iconTheme: const IconThemeData(color: neon),
      title: const Text('ADD_DATA', style: TextStyle(color: cyan, fontSize: 17, fontWeight: FontWeight.bold, letterSpacing: 4)),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1.0),
        child: Divider(color: neon, height: 1.0, thickness: 1.0),
      ),
    ),
    body: Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: GridPainter())), // Background Grid
        SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: NeonCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('> masukan data ', style: TextStyle(color: cyan, fontWeight: FontWeight.bold, letterSpacing: 3)),
                const SizedBox(height: 24),
                NeonField(ctrl: _nameCtrl, label: 'nama produk', icon: Icons.inventory_2_outlined),
                const SizedBox(height: 16),
                NeonField(ctrl: _priceCtrl, label: 'masukan harga', icon: Icons.attach_money),
                const SizedBox(height: 16),
                NeonField(ctrl: _descCtrl, label: 'deskripsi produk', icon: Icons.description_outlined),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF0066FF), neon]),
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [BoxShadow(color: neon.withOpacity(.35), blurRadius: 18)],
                    ),
                    child: ElevatedButton(
                      onPressed: _loading ? null : _simpanProduk,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))
                      ),
                      child: _loading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('EXECUTE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 4, fontSize: 14)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}