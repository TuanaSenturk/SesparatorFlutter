import 'package:flutter/material.dart';

import '../widgets/cikis_butonu.dart';
import 'anlasilamayan_komutlar_listesi.dart';
import 'konusma_listesi.dart';

/// Yönetici paneli 3. sekme: konuşma kayıtları ve anlaşılamayan komutlar.
class KayitlarEkrani extends StatelessWidget {
  const KayitlarEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Asistan Kayıtları'),
          actions: const [CikisButonu()],
          bottom: const TabBar(
            tabs: [Tab(text: 'Konuşmalar'), Tab(text: 'Anlaşılamayan')],
          ),
        ),
        body: const TabBarView(
          children: [KonusmaListesi(), AnlasilamayanKomutlarListesi()],
        ),
      ),
    );
  }
}