import 'package:flutter/material.dart';
import '../widgets/bos_durum.dart';
import '../models/hesap.dart';
import '../models/islem.dart';
import '../services/hesap_servisi.dart';
import '../utils/bicim.dart';
import '../widgets/hata_gorunumu.dart';
import '../widgets/islem_satiri.dart';

/// Hesap detayı: üstte hesap bilgisi, altta işlem geçmişi.
class HesapDetayEkrani extends StatefulWidget {
  const HesapDetayEkrani({super.key, required this.hesap});

  // Hesaplarım'dan gelen hesap. İlk çizim için kullanılır, bakiye açılışta ve yenilemede API'den tazelenir.
  final Hesap hesap;

  @override
  State<HesapDetayEkrani> createState() => _HesapDetayEkraniState();
}

class _HesapDetayEkraniState extends State<HesapDetayEkrani> {
  final _hesapServisi = HesapServisi();
  late Future<List<Islem>> _islemler;
  late Hesap _hesap = widget.hesap; // başta Hesaplarım'dan gelen değer, yenilenince güncellenir

  @override
  void initState() {
    super.initState();
    _islemler = _hesapServisi.islemleriGetir(widget.hesap.id);
    _hesabiGuncelle(); // ekran açılınca da güncel bakiye gelsin
  }

  /// Bakiyeyi sunucudan tazeler. Hata olursa eski değer kalır (işlem listesi hatayı zaten gösterir).
  Future<void> _hesabiGuncelle() async {
    try {
      final hesaplar = await _hesapServisi.hesaplariGetir();
      final guncel = hesaplar.where((h) => h.id == widget.hesap.id).firstOrNull;
      if (mounted && guncel != null) setState(() => _hesap = guncel);
    } catch (_) {
      // sessizce geç: kartta son bilinen bakiye görünür
    }
  }

  // Hesaplarım'daki _yenile ile aynı mantık; ek olarak bakiye de tazelenir
  Future<void> _yenile() async {
    final yeni = _hesapServisi.islemleriGetir(widget.hesap.id);
    // Süslü parantez şart: "=> _islemler = yeni" Future döndürür, setState hata verip ekranı yenilemez
    setState(() {
      _islemler = yeni;
    });
    try {
      // İki istek aynı anda gider, ikisi de bitince yenileme göstergesi kapanır
      await Future.wait([yeni, _hesabiGuncelle()]);
    } catch (_) {
      // Hata FutureBuilder tarafından ekranda gösterilir
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Navigator.push ile açıldığı için AppBar'da geri oku kendiliğinden çıkar
      appBar: AppBar(title: Text(_hesap.hesapAdi)),
      body: Column(
        children: [
          _HesapBilgiKarti(hesap: _hesap), // üst kısım: bakiye yenilemede güncellenir
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Hesap Hareketleri', style: Theme.of(context).textTheme.titleMedium),
            ),
          ),
          // Expanded: Column içindeki kalan alanın tamamını liste kaplasın
          Expanded(
            child: FutureBuilder<List<Islem>>(
              future: _islemler,
              builder: (context, durum) {
                if (durum.connectionState != ConnectionState.done && !durum.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (durum.hasError) {
                  return HataGorunumu(mesaj: '${durum.error}', onTekrarDene: _yenile);
                }
                final islemler = durum.data ?? [];
                if (islemler.isEmpty) {
                  return const BosDurum(
                    ikon: Icons.receipt_long,
                    mesaj: 'Bu hesapta henüz işlem yok.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: _yenile,
                  // ListView.builder: satırları sadece ekranda görünürken oluşturur,
                  // uzun işlem listelerinde de hızlı kalır
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: islemler.length,
                    itemBuilder: (context, i) =>
                        IslemSatiri(islem: islemler[i], paraBirimi: widget.hesap.paraBirimi),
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

class _HesapBilgiKarti extends StatelessWidget {
  const _HesapBilgiKarti({required this.hesap});

  final Hesap hesap;

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('IBAN', style: TextStyle(fontSize: 12, color: renkler.onSurfaceVariant)),
            const SizedBox(height: 4),
            Text(Bicim.iban(hesap.iban), style: const TextStyle(fontSize: 16, fontFamily: 'monospace')),
            const SizedBox(height: 12),
            Text('Bakiye', style: TextStyle(fontSize: 12, color: renkler.onSurfaceVariant)),
            const SizedBox(height: 4),
            Text(
              Bicim.para(hesap.bakiye, hesap.paraBirimi),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
