import 'package:flutter/material.dart';

import '../models/oturum.dart';
import 'islemler_ekrani.dart';
import 'musteriler_ekrani.dart';
import 'ayarlar_ekrani.dart';
import 'kayitlar_ekrani.dart';

/// Yöneticinin ana ekranı: müşteri ekranlarından ayrı, kendi menüsü var.
class YoneticiAnaEkrani extends StatefulWidget {
  const YoneticiAnaEkrani({super.key, required this.oturum});

  final Oturum oturum;

  @override
  State<YoneticiAnaEkrani> createState() => _YoneticiAnaEkraniState();
}

class _YoneticiAnaEkraniState extends State<YoneticiAnaEkrani> {
  int _seciliSekme = 0;

  final List<Widget> _sekmeler = const [
    MusterilerEkrani(),
    IslemlerEkrani(),
    KayitlarEkrani(),
    AyarlarEkrani(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _seciliSekme, children: _sekmeler),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _seciliSekme,
        onDestinationSelected: (i) => setState(() => _seciliSekme = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Müşteriler'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'İşlemler'),
          NavigationDestination(icon: Icon(Icons.forum_outlined), selectedIcon: Icon(Icons.forum), label: 'Kayıtlar'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Ayarlar'),
        ],
      ),
    );
  }
}