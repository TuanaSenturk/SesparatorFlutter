import 'package:flutter/material.dart';

import '../models/yonetici_islem.dart';
import '../services/yonetici_servisi.dart';
import '../widgets/cikis_butonu.dart';
import '../widgets/hata_gorunumu.dart';
import '../widgets/islem_satiri.dart';
import 'musteri_detay_ekrani.dart';

/// Hazır tarih aralıkları. Takvim (showDateRangePicker) yerine bunlar kullanılıyor:
/// uygulamada flutter_localizations yok, takvim İngilizce açılırdı.
enum _TarihAraligi {
  tumu('Tümü'),
  bugun('Bugün'),
  son7Gun('Son 7 gün'),
  buAy('Bu ay');

  const _TarihAraligi(this.ad);
  final String ad;

  /// Başlangıç günü; bitiş verilmez (bugüne kadar)
  DateTime? get baslangic {
    final simdi = DateTime.now();
    // "bugun" adı enum değeriyle çakışmasın diye gununBasi
    final gununBasi = DateTime(simdi.year, simdi.month, simdi.day);
    return switch (this) {
      tumu => null,
      bugun => gununBasi,
      son7Gun => gununBasi.subtract(const Duration(days: 6)), // bugün dahil 7 gün
      buAy => DateTime(simdi.year, simdi.month, 1),
    };
  }
}

// API'ye giden değer -> ekranda görünen ad (null: filtre yok)
const _kanallar = {null: 'Tümü', 'Web': 'Web', 'Ses': 'Sesli'};
const _durumlar = {
  null: 'Tümü',
  'Tamamlandi': 'Tamamlandı',
  'Beklemede': 'Beklemede',
  'IptalEdildi': 'İptal',
  'Basarisiz': 'Başarısız',
};

/// Yönetici paneli 2. sekme: bütün müşterilerin işlemleri, filtreler ve sayfa sayfa yükleme.
class IslemlerEkrani extends StatefulWidget {
  const IslemlerEkrani({super.key});

  @override
  State<IslemlerEkrani> createState() => _IslemlerEkraniState();
}

class _IslemlerEkraniState extends State<IslemlerEkrani> {
  final _servis = YoneticiServisi();

  // Filtreler
  _TarihAraligi _tarih = _TarihAraligi.tumu;
  String? _kanal;
  String? _durum;

  // Liste sayfa sayfa büyüdüğü için FutureBuilder yerine durum burada tutulur
  List<YoneticiIslem> _islemler = [];
  int _sayfa = 0; // yüklenen son sayfa (0: henüz yok)
  int _toplamSayfa = 1;
  int _toplamKayit = 0;
  bool _yukleniyor = false;
  String? _hata;

  // Filtre hızlı değişirse eski isteğin geç gelen yanıtı yeni listeyi bozmasın
  int _istekNo = 0;

  bool get _dahaVar => _sayfa < _toplamSayfa;

  @override
  void initState() {
    super.initState();
    _yukle(bastan: true);
  }

  /// bastan: 1. sayfayı getirip listeyi değiştirir (ilk açılış, yenileme, filtre).
  /// Değilse sonraki sayfayı listenin sonuna ekler ("Daha fazla yükle").
  Future<void> _yukle({required bool bastan}) async {
    if (!bastan && _yukleniyor) return; // düğmeye iki kez basılırsa
    final no = ++_istekNo;
    setState(() {
      _yukleniyor = true;
      _hata = null;
    });

    try {
      final yanit = await _servis.islemleriGetir(
        baslangic: _tarih.baslangic,
        kanal: _kanal,
        durum: _durum,
        sayfa: bastan ? 1 : _sayfa + 1,
      );
      if (!mounted || no != _istekNo) return;

      setState(() {
        if (bastan) {
          _islemler = yanit.kayitlar;
        } else {
          // Bu arada yeni işlem eklendiyse sayfalar kayar; aynı işlem iki kez görünmesin
          final varOlanlar = _islemler.map((i) => i.islem.id).toSet();
          _islemler = [..._islemler, ...yanit.kayitlar.where((i) => !varOlanlar.contains(i.islem.id))];
        }
        _sayfa = yanit.sayfa;
        _toplamSayfa = yanit.toplamSayfa;
        _toplamKayit = yanit.toplamKayit;
        _yukleniyor = false;
      });
    } catch (e) {
      if (!mounted || no != _istekNo) return;
      setState(() {
        _hata = '$e';
        _yukleniyor = false;
      });
      // Liste doluyken yenileme başarısız olursa eski liste kalır; hata altta görünmeyebilir, SnackBar ile bildir
      if (bastan && _islemler.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  // Filtre değişince liste boşaltılır ve 1. sayfadan baştan yüklenir
  void _filtreDegisti(VoidCallback degistir) {
    setState(() {
      degistir();
      _islemler = [];
      _sayfa = 0;
      _toplamKayit = 0;
    });
    _yukle(bastan: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('İşlemler'), actions: const [CikisButonu()]),
      body: Column(
        children: [
          _FiltreSatiri<_TarihAraligi>(
            etiket: 'Tarih',
            secenekler: {for (final t in _TarihAraligi.values) t: t.ad},
            secili: _tarih,
            onSecildi: (t) => _filtreDegisti(() => _tarih = t),
          ),
          _FiltreSatiri<String?>(
            etiket: 'Kanal',
            secenekler: _kanallar,
            secili: _kanal,
            onSecildi: (k) => _filtreDegisti(() => _kanal = k),
          ),
          _FiltreSatiri<String?>(
            etiket: 'Durum',
            secenekler: _durumlar,
            secili: _durum,
            onSecildi: (d) => _filtreDegisti(() => _durum = d),
          ),
          const Divider(height: 1),
          Expanded(child: _liste()),
        ],
      ),
    );
  }

  Widget _liste() {
    // İlk yükleme: tam ekran gösterge / hata
    if (_islemler.isEmpty) {
      if (_yukleniyor) return const Center(child: CircularProgressIndicator());
      if (_hata != null) {
        return HataGorunumu(mesaj: _hata!, onTekrarDene: () => _yukle(bastan: true));
      }
    }

    return RefreshIndicator(
      onRefresh: () => _yukle(bastan: true),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        // +2: üstte sayı satırı, altta "Daha fazla yükle" alanı
        itemCount: _islemler.length + 2,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                _islemler.isEmpty ? 'Bu filtreye uyan işlem yok.' : '$_toplamKayit işlem',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            );
          }
          if (i == _islemler.length + 1) return _listeSonu();

          final y = _islemler[i - 1];
          return IslemSatiri(
            islem: y.islem,
            paraBirimi: y.paraBirimi,
            ustBilgi: y.musteriAdSoyad,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MusteriDetayEkrani(musteriId: y.musteriId, adSoyad: y.musteriAdSoyad),
              ),
            ),
          );
        },
      ),
    );
  }

  // Listenin altı: sonraki sayfa varsa düğme, yüklenirken gösterge, hata olursa mesaj
  Widget _listeSonu() {
    if (!_dahaVar || _islemler.isEmpty) return const SizedBox(height: 24);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: _yukleniyor
            ? const CircularProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_hata != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        _hata!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Theme.of(context).colorScheme.error),
                      ),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => _yukle(bastan: false),
                    icon: const Icon(Icons.expand_more),
                    label: Text('Daha fazla yükle (${_islemler.length} / $_toplamKayit)'),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Bir filtre satırı: solda etiket, sağda yatay kayan seçim çipleri.
class _FiltreSatiri<T> extends StatelessWidget {
  const _FiltreSatiri({required this.etiket, required this.secenekler, required this.secili, required this.onSecildi});

  final String etiket;
  final Map<T, String> secenekler; // değer -> ekranda görünen ad
  final T secili;
  final ValueChanged<T> onSecildi;

  @override
  Widget build(BuildContext context) {
    // Align: çipler ekrana sığınca (ör. Kanal) satır ortaya kaymasın, diğerleri gibi soldan başlasın
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            SizedBox(width: 48, child: Text(etiket, style: Theme.of(context).textTheme.labelMedium)),
            for (final s in secenekler.entries)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(s.value),
                  selected: s.key == secili,
                  visualDensity: VisualDensity.compact,
                  // Seçili çipe tekrar basmak bir şey yapmaz (filtre zaten o)
                  onSelected: (_) {
                    if (s.key != secili) onSecildi(s.key);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
