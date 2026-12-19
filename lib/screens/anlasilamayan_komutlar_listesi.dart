import 'package:flutter/material.dart';

import '../models/anlasilamayan_komut.dart';
import '../services/yonetici_kayit_servisi.dart';
import '../utils/bicim.dart';
import '../widgets/hata_gorunumu.dart';
import 'konusma_listesi.dart';

/// En sık anlaşılamayan komutlar (aynı cümleler gruplanmış).
class AnlasilamayanKomutlarListesi extends StatefulWidget {
  const AnlasilamayanKomutlarListesi({super.key});

  @override
  State<AnlasilamayanKomutlarListesi> createState() => _AnlasilamayanKomutlarListesiState();
}

class _AnlasilamayanKomutlarListesiState extends State<AnlasilamayanKomutlarListesi> {
  final _servis = YoneticiKayitServisi();
  late Future<List<AnlasilamayanKomut>> _komutlar;

  @override
  void initState() {
    super.initState();
    _komutlar = _servis.anlasilamayanKomutlariGetir();
  }

  Future<void> _yenile() async {
    final yeni = _servis.anlasilamayanKomutlariGetir();
    setState(() {
      _komutlar = yeni;
    });
    try {
      await yeni;
    } catch (_) {
      // Hata FutureBuilder'da gösterilir
    }
  }

  // Web'deki gibi: o cümlenin kayıtları, "sadece anlaşılamayanlar" açık
  void _kayitlariAc(AnlasilamayanKomut komut) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Komutun kayıtları')),
          body: KonusmaListesi(ilkArama: komut.metin, ilkSadeceAnlasilamayan: true),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<AnlasilamayanKomut>>(
      future: _komutlar,
      builder: (context, durum) {
        // Yenilemede eski liste ekranda kalsın; gösterge sadece ilk yüklemede
        if (durum.connectionState == ConnectionState.waiting && !durum.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (durum.hasError) {
          return HataGorunumu(mesaj: '${durum.error}', onTekrarDene: _yenile);
        }

        final komutlar = durum.data!;
        return RefreshIndicator(
          onRefresh: _yenile,
          child: komutlar.isEmpty
              ? ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              Padding(
                padding: EdgeInsets.all(24),
                child: Text('Anlaşılamayan komut yok.', textAlign: TextAlign.center),
              ),
            ],
          )
              : ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: komutlar.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final k = komutlar[i];
              return ListTile(
                leading: CircleAvatar(child: Text('${k.sayi}')), // kaç kez söylendi
                title: Text('"${k.metin}"'),
                subtitle: Text(
                  'Son: ${Bicim.tarih(k.sonTarih)}'
                      '${k.hataSayisi > 0 ? ' • ${k.hataSayisi} kez hata' : ''}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _kayitlariAc(k),
              );
            },
          ),
        );
      },
    );
  }
}