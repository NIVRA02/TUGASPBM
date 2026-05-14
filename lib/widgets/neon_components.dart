import 'package:flutter/material.dart';

const Color bg       = Color(0xFF020B18);
const Color surface  = Color(0xFF061428);
const Color card     = Color(0xFF0A1F35);
const Color neon     = Color(0xFF00D4FF);
const Color cyan     = Color(0xFF00FFEE);
const Color green    = Color(0xFF00FF88);
const Color red      = Color(0xFFFF3366);
const Color textSec  = Color(0xFF7EC8E3);

class NeonCard extends StatelessWidget {
  final Widget child;
  final Color glow;
  const NeonCard({super.key, required this.child, this.glow = neon});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: card,
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: glow.withOpacity(.45)),
      boxShadow: [BoxShadow(color: glow.withOpacity(.12), blurRadius: 24, spreadRadius: 2)],
    ),
    child: child,
  );
}

class NeonField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final bool obscure;
  const NeonField({super.key, required this.ctrl, required this.label, required this.icon, this.obscure = false});

  @override
  Widget build(BuildContext context) => TextField(
    controller: ctrl,
    obscureText: obscure,
    style: const TextStyle(color: cyan, fontSize: 14, letterSpacing: 2),
    cursorColor: neon,
    decoration: InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: textSec, fontSize: 12, letterSpacing: 2),
      prefixIcon: Icon(icon, color: neon, size: 18),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: neon),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: cyan, width: 1.5),
      ),
      filled: true,
      fillColor: surface,
    ),
  );
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFF0A2540)..strokeWidth = .5;
    const s = 40.0;
    for (double x = 0; x < size.width; x += s) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += s) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }
  @override
  bool shouldRepaint(_) => false;
}

void showNeonSnack(BuildContext ctx, String msg, Color color) =>
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontFamily: 'Courier', letterSpacing: 2)),
      backgroundColor: card,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: BorderSide(color: color),
      ),
    ));