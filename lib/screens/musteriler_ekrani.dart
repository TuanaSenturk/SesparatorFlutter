import 'package:flutter/material.dart';
import '../widgets/bos_durum.dart';
import '../models/yonetici_musteri.dart';
import '../services/yonetici_servisi.dart';
import '../utils/bicim.dart';
import '../widgets/cikis_butonu.dart';
import '../widgets/hata_gorunumu.dart';
import '../widgets/musteri_durum_etiketi.dart';
import 'musteri_detay_ekrani.dart';

/// Yönetici paneli 1. sekme: müşteri listesi ve arama.
class MusterilerEkrani extends StatefulWidget {
  const MusterilerEkrani({super.key});

  @override
  State<MusterilerEkrani> createState() => _MusterilerEkraniState();
}

class _MusterilerEkraniState extends State<MusterilerEkrani> {
  final _servis = YoneticiServisi();
  final _aramaKutusu = TextEditingController();

  String _arama = ''; // son gönderilen arama (kutudaki yazı değil)
  late Future<List<YoneticiMusteri>> _musteriler;

  @override
  void initState() {
    super.initState();
    _musteriler = _servis.musterileriGetir();
  }

  @override
  void dispose() {
    _aramaKutusu.dispose();
    super.dispose();
  }

  // Hesaplarım'daki _yenile ile aynı mantık
  Future<void> _yenile() async {
    final yeni = _servis.musterileriGetir(arama: _arama);
    setState(() {
      _musteriler = yeni;
    });
    try {
      await yeni;
    } catch (_) {
      // Hata FutureBuilder tarafından ekranda gösterilir
    }
  }

  // Klavyedeki ara tuşu
  void _ara(String metin) {
    _arama = metin.trim();
    _yenile();
  }

  void _aramayiTemizle() {
    _aramaKutusu.clear();
    if (_arama.isNotEmpty) _ara('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Müşteriler'), actions: const [CikisButonu()]),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _aramaKutusu,
              textInputAction: TextInputAction.search, // klavyede "ara" tuşu
              onSubmitted: _ara,
              decoration: InputDecoration(
                hintText: 'Ad, soyad veya e-posta',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Temizle',
                  icon: const Icon(Icons.clear),
                  onPressed: _aramayiTemizle,
                ),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<YoneticiMusteri>>(
              future: _musteriler,
              builder: (context, durum) {
                if (durum.connectionState != ConnectionState.done && !durum.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (durum.hasError) {
                  return HataGorunumu(mesaj: '${durum.error}', onTekrarDene: _yenile);
                }
                final musteriler = durum.data ?? [];
                if (musteriler.isEmpty) {
                  return const BosDurum(
                    ikon: Icons.search_off,
                    mesaj: 'Müşteri bulunamadı.',
                  );
                }
                return RefreshIndicator(
                  onRefresh: _yenile,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: musteriler.length + 1, // +1: üstteki sayı satırı
                    separatorBuilder: (_, i) => i == 0 ? const SizedBox.shrink() : const Divider(height: 1),
                    itemBuilder: (context, i) {
                      if (i == 0) {
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                          child: Text(
                            '${musteriler.length} müşteri',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        );
                      }
                      return _MusteriSatiri(musteri: musteriler[i - 1]);
                    },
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

class _MusteriSatiri extends StatelessWidget {
  const _MusteriSatiri({required this.musteri});

  final YoneticiMusteri musteri;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Text(musteri.adSoyad.isEmpty ? '?' : musteri.adSoyad[0]),
      ),
      title: Text(musteri.adSoyad),
      subtitle: Text(musteri.eposta, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(Bicim.para(musteri.toplamBakiye), style: const TextStyle(fontWeight: FontWeight.bold)),
          // Sadece kilitliyse etiket: listenin çoğu aktif, her satırda "Aktif" yazması kalabalık eder
          if (!musteri.aktifMi) ...[
            const SizedBox(height: 4),
            MusteriDurumEtiketi(musteri: musteri),
          ],
        ],
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MusteriDetayEkrani(musteriId: musteri.id, adSoyad: musteri.adSoyad),
        ),
      ),
    );
  }
}
