import 'package:flutter/material.dart';
import '../widgets/bos_durum.dart';
import '../models/kart.dart';
import '../services/kart_servisi.dart';
import '../services/veri_bildirimi.dart';
import '../utils/bicim.dart';
import '../widgets/cikis_butonu.dart';
import '../widgets/hata_gorunumu.dart';
import 'kart_borcu_ode_ekrani.dart';

/// Kartlarım: maskeli kart no, limit, borç, son ödeme tarihi ve borç ödeme düğmesi.
class KartlarimEkrani extends StatefulWidget {
  const KartlarimEkrani({super.key});

  @override
  State<KartlarimEkrani> createState() => _KartlarimEkraniState();
}

class _KartlarimEkraniState extends State<KartlarimEkrani> {
  final _kartServisi = KartServisi();
  late Future<List<Kart>> _kartlar;

  @override
  void initState() {
    super.initState();
    _kartlar = _kartServisi.kartlariGetir();
    // Asistanla kart borcu ödenince bu sekme de yenilensin (IndexedStack'te canlı kalıyor)
    VeriBildirimi.kartlar.addListener(_bildirimGeldi);
  }

  @override
  void dispose() {
    VeriBildirimi.kartlar.removeListener(_bildirimGeldi);
    super.dispose();
  }

  void _bildirimGeldi() => _yenile();

  Future<void> _yenile() async {
    final yeni = _kartServisi.kartlariGetir();
    setState(() {
      _kartlar = yeni;
    });
    try {
      await yeni;
    } catch (_) {
      // Hata FutureBuilder'da gösterilir
    }
  }

  Future<void> _borcOde(Kart kart) async {
    final odendi = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => KartBorcuOdeEkrani(kart: kart)),
    );
    if (odendi == true) _yenile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kartlarım'), actions: const [CikisButonu()]),
      body: FutureBuilder<List<Kart>>(
        future: _kartlar,
        builder: (context, durum) {
          // Sadece ilk yüklemede tam ekran gösterge; yenilerken eski liste ekranda kalır
          if (durum.connectionState != ConnectionState.done && !durum.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (durum.hasError) {
            return HataGorunumu(mesaj: '${durum.error}', onTekrarDene: _yenile);
          }
          final kartlar = durum.data ?? [];
          if (kartlar.isEmpty) {
            return const BosDurum(
              ikon: Icons.credit_card_off,
              mesaj: 'Henüz bir kartınız yok.',
            );
          }
          return RefreshIndicator(
            onRefresh: _yenile,
            child: ListView(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                for (final kart in kartlar) _KartKarti(kart: kart, onBorcOde: () => _borcOde(kart)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _KartKarti extends StatelessWidget {
  const _KartKarti({required this.kart, required this.onBorcOde});

  final Kart kart;
  final VoidCallback onBorcOde;

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.credit_card, color: renkler.primary),
                const SizedBox(width: 8),
                Text(kart.maskeliKartNo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 16),
            _Satir('Kart limiti', Bicim.para(kart.limit)),
            _Satir('Güncel borç', Bicim.para(kart.borc)),
            _Satir('Kullanılabilir limit', Bicim.para(kart.kullanilabilirLimit)),
            _Satir('Son ödeme tarihi', Bicim.gun(kart.sonOdemeTarihi)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                // Borç yoksa düğme pasif
                onPressed: kart.borc > 0 ? onBorcOde : null,
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Borç Öde'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Satir extends StatelessWidget {
  const _Satir(this.etiket, this.deger);

  final String etiket;
  final String deger;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(etiket), Text(deger, style: const TextStyle(fontWeight: FontWeight.w600))],
      ),
    );
  }
}
