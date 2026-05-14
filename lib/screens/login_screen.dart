import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../widgets/neon_components.dart';
import 'katalog_screen.dart';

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
      showNeonSnack(context, 'MISSING CREDENTIALS', red);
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
        showNeonSnack(context, 'ACCESS GRANTED', green);
        Navigator.pushReplacement(context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 500),
              pageBuilder: (_, __, ___) => const HalamanKatalog(),
              transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
            ));
      } else {
        showNeonSnack(context, 'ACCESS DENIED', red);
      }
    } catch (e) {
      if (mounted) showNeonSnack(context, 'SYSTEM ERR: $e', red);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(children: [
      Positioned.fill(child: CustomPaint(painter: GridPainter())),
      Positioned(top: -80, left: 0, right: 0,
          child: Container(height: 260,
              decoration: BoxDecoration(gradient: RadialGradient(
                  colors: [neon.withOpacity(.1), Colors.transparent])))),
      Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: FadeTransition(opacity: _fade, child: SlideTransition(position: _slide,
          child: Column(children: [
            const Icon(Icons.fingerprint, size: 60, color: neon),
            const SizedBox(height: 8),
            ShaderMask(
              shaderCallback: (b) => const LinearGradient(colors: [neon, cyan]).createShader(b),
              child: const Text('SELAMAT DATANG', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 12)),
            ),
            const Text('masukan nim dan paswword', style: TextStyle(color: textSec, fontSize: 10, letterSpacing: 3)),
            const SizedBox(height: 36),
            NeonCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('> MASUKAN DATA', style: TextStyle(color: cyan, fontWeight: FontWeight.bold, letterSpacing: 3)),
              const SizedBox(height: 20),
              NeonField(ctrl: _nimCtrl, label: 'USERNAME (NIM)', icon: Icons.person_outline),
              const SizedBox(height: 14),
              NeonField(ctrl: _passCtrl, label: 'PASSWORD', icon: Icons.lock_outline, obscure: true),
              const SizedBox(height: 22),
              SizedBox(width: double.infinity, height: 50,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF0066FF), neon]),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [BoxShadow(color: neon.withOpacity(.35), blurRadius: 18)],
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
                Container(width: 6, height: 6, decoration: const BoxDecoration(color: green, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                const Text('SECURE CONNECTION', style: TextStyle(color: textSec, fontSize: 10, letterSpacing: 2)),
              ]),
            ])),
          ]),
        )),
      )),
    ]),
  );
}