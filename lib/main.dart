import 'package:flutter/material.dart';
import 'widgets/neon_components.dart';
import 'screens/login_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PBM',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      fontFamily: 'Courier',
      colorScheme: const ColorScheme.dark(primary: neon, surface: surface),
    ),
    home: const HalamanLogin(),
  );
}