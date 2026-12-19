import 'package:flutter/material.dart';

import '../models/hesap.dart';
import '../models/yonetici_musteri.dart';
import '../services/yonetici_servisi.dart';
import '../utils/bicim.dart';
import '../widgets/hata_gorunumu.dart';
import '../widgets/islem_satiri.dart';
import '../widgets/musteri_durum_etiketi.dart';

/// Yönetici: bir müşterinin bilgileri, hesapları ve son 20 işlemi.
/// Müşteriler listesinden ve İşlemler ekranından açılır.
class MusteriDetayEkrani extends StatefulWidget {
  const MusteriDetayEkrani({super.key, required this.musteriId, this.adSoyad});

  final String musteriId;
  final String? adSoyad; // veri gelene kadar başlıkta görünür

  @override
  State<MusteriDetayEkrani> createState() => _MusteriDetayEkraniState();
}

class _MusteriDetayEkraniState extends State<MusteriDetayEkrani> {
  final _servis = YoneticiServisi();
  late Future<YoneticiMusteriDetay> _detay;

  @override
  void initState() {
    super.initState();
    _detay = _servis.musteriDetayGetir(widget.musteriId);
  }

  Future<void> _yenile() async {
    final yeni = _servis.musteriDetayGetir(widget.musteriId);
    setState(() {
      _detay = yeni;
    });
    try {
      await yeni;
    } catch (_) {
      // Hata FutureBuilder tarafından ekranda gösterilir
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.adSoyad ?? 'Müşteri')),
      body: FutureBuilder<YoneticiMusteriDetay>(
        future: _detay,
        builder: (context, durum) {
          if (durum.connectionState != ConnectionState.done && !durum.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          // 404'te sunucunun mesajı ("Müşteri bulunamadı.") görünür
          if (durum.hasError) {
            return HataGorunumu(mesaj: '${durum.error}', onTekrarDene: _yenile);
          }
          final d = durum.data!;
          final baslik = Theme.of(context).textTheme.titleMedium;

          return RefreshIndicator(
            onRefresh: _yenile,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _MusteriBilgiKarti(musteri: d.musteri),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text('Hesaplar', style: baslik),
                ),
                if (d.hesaplar.isEmpty)
                  const ListTile(title: Text('Hesap yok.'))
                else
                  for (final h in d.hesaplar) _HesapSatiri(hesap: h),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text('Son İşlemler', style: baslik),
                ),
                if (d.sonIslemler.isEmpty)
                  const ListTile(title: Text('Henüz işlem yok.'))
                else
                  for (final i in d.sonIslemler)
                    IslemSatiri(islem: i.islem, paraBirimi: i.paraBirimi),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MusteriBilgiKarti extends StatelessWidget {
  const _MusteriBilgiKarti({required this.musteri});

  final YoneticiMusteri musteri;

  @override
  Widget build(BuildContext context) {
    final soluk = TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(musteri.adSoyad,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
                MusteriDurumEtiketi(musteri: musteri),
              ],
            ),
            const SizedBox(height: 4),
            Text(musteri.eposta, style: soluk),
            const SizedBox(height: 12),
            Text('Toplam bakiye (TL hesaplar) · ${musteri.hesapSayisi} hesap', style: soluk),
            const SizedBox(height: 4),
            Text(Bicim.para(musteri.toplamBakiye),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _HesapSatiri extends StatelessWidget {
  const _HesapSatiri({required this.hesap});

  final Hesap hesap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Icon(hesap.hesapTuru == 'Vadesiz' ? Icons.account_balance_wallet : Icons.savings, size: 20),
      ),
      title: Text(hesap.hesapAdi),
      subtitle: Text(Bicim.iban(hesap.iban), style: const TextStyle(fontSize: 12)),
      trailing: Text(Bicim.para(hesap.bakiye, hesap.paraBirimi),
          style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}
