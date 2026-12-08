import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/harcama_ozeti.dart';
import '../services/harcama_servisi.dart';
import '../utils/bicim.dart';
import '../widgets/hata_gorunumu.dart';
import '../widgets/islem_satiri.dart';

/// Aylık harcama özeti: üstte ay seçici, altında toplamlar ve o ayın işlemleri.
/// Hesaplarım'dan ve asistanın "Harcama özetini aç" düğmesinden açılır.
class AylikHarcamaEkrani extends StatefulWidget {
  // yil ve ay verilmezse bu ay açılır (asistan, cevap verdiği ayı gönderir)
  const AylikHarcamaEkrani({super.key, this.yil, this.ay});

  final int? yil;
  final int? ay;

  @override
  State<AylikHarcamaEkrani> createState() => _AylikHarcamaEkraniState();
}

class _AylikHarcamaEkraniState extends State<AylikHarcamaEkrani> {
  static final DateFormat _ayBicimi = DateFormat('MMMM yyyy', 'tr_TR');

  final _servis = HarcamaServisi();
  late DateTime _donem; // seçili ay (gün her zaman 1)
  late Future<HarcamaOzeti> _ozet;

  @override
  void initState() {
    super.initState();
    final bugun = DateTime.now();
    _donem = DateTime(widget.yil ?? bugun.year, widget.ay ?? bugun.month);
    _ozet = _servis.getir(_donem.year, _donem.month);
  }

  // Gelecekteki aylar seçilemez (API de 400 döner)
  bool get _buAyMi {
    final bugun = DateTime.now();
    return _donem.year == bugun.year && _donem.month == bugun.month;
  }

  /// [fark]: -1 önceki ay, +1 sonraki ay. DateTime ay taşmasını kendisi düzeltir (ay 0 -> geçen yılın aralığı).
  void _ayDegistir(int fark) {
    setState(() {
      _donem = DateTime(_donem.year, _donem.month + fark);
      _ozet = _servis.getir(_donem.year, _donem.month);
    });
  }

  // Hesaplarım'daki _yenile ile aynı mantık
  Future<void> _yenile() async {
    final yeni = _servis.getir(_donem.year, _donem.month);
    setState(() {
      _ozet = yeni;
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
      appBar: AppBar(title: const Text('Aylık Harcama')),
      body: Column(
        children: [
          _AySecici(
            baslik: _ayBicimi.format(_donem),
            onOnceki: () => _ayDegistir(-1),
            onSonraki: _buAyMi ? null : () => _ayDegistir(1), // null: düğme pasif
          ),
          Expanded(
            child: FutureBuilder<HarcamaOzeti>(
              future: _ozet,
              builder: (context, durum) {
                // Ay değişince eski ayın verisi görünmesin; aşağı çekip yenilerken ise eski veri kalsın
                final veri = durum.data;
                final baskaAyinVerisi =
                    veri != null && (veri.yil != _donem.year || veri.ay != _donem.month);
                if (durum.connectionState != ConnectionState.done && (veri == null || baskaAyinVerisi)) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (durum.hasError) {
                  return HataGorunumu(mesaj: '${durum.error}', onTekrarDene: _yenile);
                }
                final ozet = veri!;
                return RefreshIndicator(
                  onRefresh: _yenile,
                  // 0. satır özet kartları, sonrakiler işlemler
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: ozet.islemler.length + 1,
                    itemBuilder: (context, i) => i == 0
                        ? _Ozet(ozet: ozet)
                        : IslemSatiri(islem: ozet.islemler[i - 1]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---- Ekranın parçaları ----

/// [<] Aralık 2026 [>]
class _AySecici extends StatelessWidget {
  const _AySecici({required this.baslik, required this.onOnceki, required this.onSonraki});

  final String baslik;
  final VoidCallback onOnceki;
  final VoidCallback? onSonraki;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(tooltip: 'Önceki ay', icon: const Icon(Icons.chevron_left), onPressed: onOnceki),
          Expanded(
            child: Text(
              baslik,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          IconButton(tooltip: 'Sonraki ay', icon: const Icon(Icons.chevron_right), onPressed: onSonraki),
        ],
      ),
    );
  }
}

/// Toplam, transfer / kart ödemesi dağılımı, en çok para gönderilen kişi ve liste başlığı
class _Ozet extends StatelessWidget {
  const _Ozet({required this.ozet});

  final HarcamaOzeti ozet;

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    // Toplamın ne kadarı transfer: çubuğun dolu kısmı (toplam 0 ise bölme yapılmaz)
    final transferOrani = ozet.toplam == 0 ? 0.0 : ozet.transferToplami / ozet.toplam;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            color: renkler.primary,
            margin: EdgeInsets.zero,
            // SizedBox: Column içinde kart yazı kadar daralmasın, satırı doldursun
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Toplam Harcama', style: TextStyle(color: renkler.onPrimary, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text(
                      Bicim.para(ozet.toplam),
                      style: TextStyle(color: renkler.onPrimary, fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _KucukKart(
                  baslik: 'Transferler (${ozet.transferSayisi})',
                  tutar: ozet.transferToplami,
                  ikon: Icons.north_east,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KucukKart(
                  baslik: 'Kart borcu ödemesi',
                  tutar: ozet.kartOdemeToplami,
                  ikon: Icons.credit_card,
                ),
              ),
            ],
          ),
          if (ozet.toplam > 0) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: transferOrani,
                minHeight: 8,
                // dolu kısım transfer, boş kısım kart ödemesi
                backgroundColor: renkler.tertiaryContainer,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Transfer %${(transferOrani * 100).round()}  ·  Kart ödemesi %${100 - (transferOrani * 100).round()}',
              style: TextStyle(fontSize: 12, color: renkler.onSurfaceVariant),
            ),
          ],
          if (ozet.enCokGonderilen != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(child: Icon(Icons.person_outline)),
              title: const Text('En çok para gönderdiğiniz kişi'),
              subtitle: Text(ozet.enCokGonderilen!),
              trailing: Text(
                Bicim.para(ozet.enCokGonderilenTutar),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          const SizedBox(height: 12),
          Text('İşlemler', style: Theme.of(context).textTheme.titleMedium),
          if (ozet.bosMu)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('Seçilen ayda harcama yok.')),
            ),
        ],
      ),
    );
  }
}

class _KucukKart extends StatelessWidget {
  const _KucukKart({required this.baslik, required this.tutar, required this.ikon});

  final String baslik;
  final double tutar;
  final IconData ikon;

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(ikon, size: 20, color: renkler.primary),
            const SizedBox(height: 6),
            Text(baslik, style: TextStyle(fontSize: 12, color: renkler.onSurfaceVariant)),
            const SizedBox(height: 2),
            Text(Bicim.para(tutar), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
