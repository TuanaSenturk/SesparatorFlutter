import 'package:flutter/material.dart';

import '../models/konusma_kaydi.dart';
import '../services/yonetici_kayit_servisi.dart';
import '../utils/bicim.dart';
import '../widgets/hata_gorunumu.dart';
import 'musteri_detay_ekrani.dart';

/// Asistan konuşma kayıtları: arama, "sadece anlaşılamayanlar" filtresi, 50'şer sayfa.
class KonusmaListesi extends StatefulWidget {
  const KonusmaListesi({super.key, this.ilkArama = '', this.ilkSadeceAnlasilamayan = false});

  // Anlaşılamayan komutlar listesinden açılınca filtre hazır gelir
  final String ilkArama;
  final bool ilkSadeceAnlasilamayan;

  @override
  State<KonusmaListesi> createState() => _KonusmaListesiState();
}

class _KonusmaListesiState extends State<KonusmaListesi> {
  final _servis = YoneticiKayitServisi();
  late final TextEditingController _aramaKutusu;

  // Filtreler
  late String _arama;
  late bool _sadeceAnlasilamayan;

  // Liste sayfa sayfa büyüdüğü için durum burada tutulur (İşlemler ekranındaki gibi)
  List<KonusmaKaydi> _kayitlar = [];
  int _sayfa = 0;
  int _toplamSayfa = 1;
  int _toplamKayit = 0;
  bool _yukleniyor = false;
  String? _hata;
  int _istekNo = 0;

  bool get _dahaVar => _sayfa < _toplamSayfa;

  @override
  void initState() {
    super.initState();
    _arama = widget.ilkArama;
    _sadeceAnlasilamayan = widget.ilkSadeceAnlasilamayan;
    _aramaKutusu = TextEditingController(text: _arama);
    _yukle(bastan: true);
  }

  @override
  void dispose() {
    _aramaKutusu.dispose();
    super.dispose();
  }

  Future<void> _yukle({required bool bastan}) async {
    if (!bastan && _yukleniyor) return;
    final no = ++_istekNo;
    setState(() {
      _yukleniyor = true;
      _hata = null;
    });

    try {
      final yanit = await _servis.konusmalariGetir(
        sadeceAnlasilamayan: _sadeceAnlasilamayan,
        arama: _arama,
        sayfa: bastan ? 1 : _sayfa + 1,
      );
      if (!mounted || no != _istekNo) return;

      setState(() {
        if (bastan) {
          _kayitlar = yanit.kayitlar;
        } else {
          final varOlanlar = _kayitlar.map((k) => k.id).toSet();
          _kayitlar = [..._kayitlar, ...yanit.kayitlar.where((k) => !varOlanlar.contains(k.id))];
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
      if (bastan && _kayitlar.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  void _filtreDegisti(VoidCallback degistir) {
    setState(() {
      degistir();
      _kayitlar = [];
      _sayfa = 0;
      _toplamKayit = 0;
    });
    _yukle(bastan: true);
  }

  void _aramayiTemizle() {
    _aramaKutusu.clear();
    if (_arama.isNotEmpty) _filtreDegisti(() => _arama = '');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            controller: _aramaKutusu,
            maxLength: 500, // sunucudaki sınır (KonusmaFiltresi.Arama)
            textInputAction: TextInputAction.search,
            onSubmitted: (metin) => _filtreDegisti(() => _arama = metin.trim()),
            decoration: InputDecoration(
              hintText: 'Söylenen cümle veya müşteri adı',
              prefixIcon: const Icon(Icons.search),
              counterText: '', // karakter sayacını gizle
              suffixIcon: IconButton(
                tooltip: 'Temizle',
                icon: const Icon(Icons.clear),
                onPressed: _aramayiTemizle,
              ),
            ),
          ),
        ),
        SwitchListTile(
          dense: true,
          title: const Text('Sadece anlaşılamayanlar'),
          value: _sadeceAnlasilamayan,
          onChanged: (deger) => _filtreDegisti(() => _sadeceAnlasilamayan = deger),
        ),
        const Divider(height: 1),
        Expanded(child: _liste()),
      ],
    );
  }

  Widget _liste() {
    if (_kayitlar.isEmpty) {
      if (_yukleniyor) return const Center(child: CircularProgressIndicator());
      if (_hata != null) {
        return HataGorunumu(mesaj: _hata!, onTekrarDene: () => _yukle(bastan: true));
      }
    }

    return RefreshIndicator(
      onRefresh: () => _yukle(bastan: true),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _kayitlar.length + 2, // üstte sayı, altta "Daha fazla yükle"
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                _kayitlar.isEmpty ? 'Bu filtreye uyan kayıt yok.' : '$_toplamKayit kayıt',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            );
          }
          if (i == _kayitlar.length + 1) return _listeSonu();
          return _KonusmaSatiri(kayit: _kayitlar[i - 1]);
        },
      ),
    );
  }

  Widget _listeSonu() {
    if (!_dahaVar || _kayitlar.isEmpty) return const SizedBox(height: 24);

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
              label: Text('Daha fazla yükle (${_kayitlar.length} / $_toplamKayit)'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bir konuşma: dokununca açılır, sonuç ve işlem bilgisi görünür.
class _KonusmaSatiri extends StatelessWidget {
  const _KonusmaSatiri({required this.kayit});

  final KonusmaKaydi kayit;

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;

    return ExpansionTile(
      leading: Icon(
        kayit.anlasilamadiMi ? Icons.help_outline : Icons.check_circle_outline,
        color: kayit.anlasilamadiMi ? renkler.error : renkler.primary,
      ),
      title: Text('"${kayit.soylenenMetin}"'),
      subtitle: Text('${kayit.musteriAdSoyad} • ${Bicim.tarih(kayit.tarih)} • ${kayit.niyetAdi}'),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (kayit.sonuc != null) Text('Sonuç: ${kayit.sonuc}'),
        if (kayit.islemBilgisi != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              kayit.islemBilgisi!,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            // Cevat'ın müşteri detay ekranı
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MusteriDetayEkrani(
                  musteriId: kayit.musteriId,
                  adSoyad: kayit.musteriAdSoyad,
                ),
              ),
            ),
            icon: const Icon(Icons.person_outline),
            label: const Text('Müşteriyi aç'),
          ),
        ),
      ],
    );
  }
}