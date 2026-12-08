import 'dart:async';

import 'package:flutter/material.dart';

import '../models/asistan_yaniti.dart';
import '../models/sohbet_mesaji.dart';
import '../services/api_servisi.dart';
import '../services/asistan_servisi.dart';
import '../services/veri_bildirimi.dart';
import '../widgets/cikis_butonu.dart';
import '../widgets/mesaj_balonu.dart';
import '../widgets/mikrofon_butonu.dart';
import '../services/ses_oynatici.dart';

/// Asistan sekmesi: yazılı komut gönderme ve mesaj balonları.
class AsistanEkrani extends StatefulWidget {
  const AsistanEkrani({super.key});

  @override
  State<AsistanEkrani> createState() => _AsistanEkraniState();
}

class _AsistanEkraniState extends State<AsistanEkrani> {
  // Dokununca gönderilen örnek komutlar
  static const _oneriler = ['Bakiyem ne kadar?', 'Bu ay ne kadar harcadım?', 'Anneme 500 TL gönder'];

  final _servis = AsistanServisi();
  final _metin = TextEditingController();
  final List<SohbetMesaji> _mesajlar = [
    SohbetMesaji.asistan(
      'Merhaba! Bakiyenizi, kart borcunuzu ya da aylık harcamanızı sorabilir, '
      'kayıtlı alıcılarınıza para gönderebilir veya yeni alıcı ekleyebilirsiniz.',
    ),
  ];
  bool _bekleniyor = false; // yanıt gelene kadar gönder butonu pasif
  bool _dinleniyor = false; // mikrofon kayıttayken metin kutusu salt okunur
  final _oynatici = SesOynatici();
  bool _sesAcik = true; // AppBar'daki hoparlör düğmesi; kapalıyken yanıtlar sadece yazılı

  // Sunucuda onay bekleyen işlem (transfer, kart ödemesi ya da alıcı ekleme). Sunucu 5 dk sonra geçersiz sayar.
  static const _onayBeklemeSuresi = Duration(minutes: 5);
  AsistanYaniti? _bekleyen;
  Timer? _bekleyenSuresi;

  @override
  void dispose() {
    _bekleyenSuresi?.cancel();
    _metin.dispose();
    _oynatici.dispose();
    super.dispose();
  }

  /// Yanıta göre onay panelini açar ya da kapatır. Diğer yanıtlarda bekleyen işlem sunucuda durur.
  void _bekleyeniGuncelle(AsistanYaniti yanit) {
    if (yanit.onayGerekli) {
      _bekleyen = yanit;
      _bekleyenSuresi?.cancel();
      _bekleyenSuresi = Timer(_onayBeklemeSuresi, () {
        if (mounted) {
          setState(() {
            _bekleyen = null;
          });
        }
      });
    } else if (yanit.niyet == 'ONAY' || yanit.niyet == 'IPTAL') {
      _bekleyen = null;
      _bekleyenSuresi?.cancel();
    }
  }

  /// [metin] verilirse (öneri çipi) onu, verilmezse metin alanındakini gönderir.
  Future<void> _gonder([String? metin]) async {
    final gonderilecek = (metin ?? _metin.text).trim();
    if (gonderilecek.isEmpty || _bekleniyor) return; // boş mesaj ve çift gönderim engeli
    _oynatici.durdur(); // kullanıcı yeni komut verdi: asistan sözünü kessin

    setState(() {
      _mesajlar.add(SohbetMesaji.kullanici(gonderilecek));
      _bekleniyor = true;
    });
    _metin.clear();

    try {
      final yanit = await _servis.mesajGonder(gonderilecek);
      if (!mounted) return; // ekran kapandıysa setState çağırma
      // Onaylanan işlemin türü: _bekleyeniGuncelle paneli kapatmadan önce okunur
      final onaylanan = yanit.niyet == 'ONAY' ? _bekleyen?.niyet : null;
      _sekmeleriBilgilendir(onaylanan);
      setState(() {
        _mesajlar.add(SohbetMesaji.asistan(
          yanit.mesaj,
          bekleyenTransfer: yanit.onayGerekli ? yanit.bekleyenTransfer : null,
          eylem: _eylem(yanit, onaylanan),
        ));
        _bekleyeniGuncelle(yanit);
      });
      _seslendir(yanit.mesaj); // await yok: ses gelene kadar gönder butonu kilitli kalmasın
    } on ApiHatasi catch (e) {
      if (!mounted) return;
      setState(() => _mesajlar.add(SohbetMesaji.hata(e.mesaj)));
    } finally {
      if (mounted) setState(() => _bekleniyor = false);
    }
  }

  /// Transfer ya da kart ödemesi onaylandıysa arka plandaki Hesaplarım / Kartlarım sekmeleri yenilenir.
  /// Onay başarısız olsa da (ör. bakiye değişti) yenilemenin zararı yok.
  void _sekmeleriBilgilendir(String? onaylanan) {
    if (onaylanan == 'PARA_TRANSFERI' || onaylanan == 'KART_BORCU_ODE') VeriBildirimi.hesaplarDegisti();
    if (onaylanan == 'KART_BORCU_ODE') VeriBildirimi.kartlarDegisti();
  }

  /// Balonun altına konacak düğme: harcama cevabında ilgili ay, alıcı ekleme onayında alıcı listesi
  MesajEylemi? _eylem(AsistanYaniti yanit, String? onaylanan) {
    if (yanit.niyet == 'AYLIK_HARCAMA' && yanit.yil != null && yanit.ay != null) {
      return HarcamaOzetiniAc(yanit.yil!, yanit.ay!);
    }
    if (onaylanan == 'ALICI_EKLE') return const KayitliAlicilaraGit();
    return null;
  }

  /// Asistanın yanıtını sesli okur. Ses kapalıysa bir şey yapmaz.
  Future<void> _seslendir(String metin) async {
    if (!_sesAcik) return;
    try {
      await _oynatici.seslendir(metin);
    } on ApiHatasi catch (e) {
      _sesHatasi('Sesli yanıt verilemedi: ${e.mesaj}');
    } catch (_) {
      _sesHatasi('Ses çalınamadı.'); // audioplayers tarafındaki hata
    }
  }

  // Yazılı yanıt zaten ekranda; ses hatası sohbete kırmızı balon olarak değil, SnackBar olarak çıkar
  void _sesHatasi(String mesaj) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mesaj)));
  }

  @override
  Widget build(BuildContext context) {
    // "Yazıyor" göstergesi listenin en altında ek bir satır olarak çizilir
    final satirSayisi = _mesajlar.length + (_bekleniyor ? 1 : 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Asistan'),
        actions: [
          IconButton(
            tooltip: _sesAcik ? 'Sesli yanıtı kapat' : 'Sesli yanıtı aç',
            icon: Icon(_sesAcik ? Icons.volume_up : Icons.volume_off),
            onPressed: () {
              setState(() => _sesAcik = !_sesAcik);
              if (!_sesAcik) _oynatici.durdur();
            },
          ),
          const CikisButonu(),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            // reverse: liste alttan başlar, yeni mesaj gelince kaydırma kendiliğinden altta kalır.
            // Bu yüzden 0. satır en alttaki (en yeni) satırdır, indeks ters çevrilir.
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(12),
              itemCount: satirSayisi,
              itemBuilder: (context, i) {
                if (_bekleniyor && i == 0) return const _YaziyorGostergesi();
                final sira = _bekleniyor ? i - 1 : i; // gösterge varsa bir kaydır
                return MesajBalonu(mesaj: _mesajlar[_mesajlar.length - 1 - sira]);
              },
            ),
          ),
          // İşlem onay beklerken öneri çiplerinin yerine onay paneli çıkar
          if (_bekleyen != null)
            _OnayPaneli(
              mesaj: _bekleyen!.mesaj,
              aktif: !_bekleniyor && !_dinleniyor,
              onCevap: _gonder, // düğme de sesle aynı yoldan "Evet" / "Vazgeç" gönderir
            )
          else
            _OneriCipleri(oneriler: _oneriler, aktif: !_bekleniyor, onSecildi: _gonder),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _metin,
                      readOnly: _dinleniyor,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 1000, // API'deki MaxLength(1000) kuralı
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _gonder(),
                      decoration: InputDecoration(
                        hintText: _dinleniyor
                            ? 'Dinleniyor… bitirmek için tekrar dokunun'
                            : 'Bir komut yazın…',
                        border: const OutlineInputBorder(),
                        counterText: '', // karakter sayacını gizle
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Dokun-konuş: algılanan metin yazılı komutla aynı yoldan asistana gider
                  MikrofonButonu(
                    aktif: !_bekleniyor,
                    onMetin: (metin) => _gonder(metin),
                    // Anlaşılamadı / bağlantı / izin hataları yazılı komuttaki gibi sohbette görünür
                    onHata: (mesaj) {
                      if (!mounted) return; // yanıt gelmeden çıkış yapıldıysa
                      setState(() {
                        _mesajlar.add(SohbetMesaji.hata(mesaj));
                      });
                    },
                    onDurumDegisti: (dinleniyor) {
                      if (!mounted) return;
                      if (dinleniyor) _oynatici.durdur(); // asistanın sesi kayda karışmasın
                      setState(() {
                        _dinleniyor = dinleniyor;
                      });
                    },
                  ),
                  const SizedBox(width: 4),
                  IconButton.filled(
                    tooltip: 'Gönder',
                    icon: const Icon(Icons.send),
                    onPressed: _bekleniyor ? null : () => _gonder(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Asistan yanıtı beklenirken sol tarafta görünen "yazıyor" balonu
class _YaziyorGostergesi extends StatelessWidget {
  const _YaziyorGostergesi();

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: renkler.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: 8),
            Text('Asistan yazıyor…', style: TextStyle(color: renkler.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

/// Onay bekleyen işlem: asistanın sorusu ve Vazgeç / Onayla düğmeleri
class _OnayPaneli extends StatelessWidget {
  const _OnayPaneli({required this.mesaj, required this.aktif, required this.onCevap});

  final String mesaj;
  final bool aktif; // yanıt beklenirken ya da mikrofon dinlerken pasif
  final ValueChanged<String> onCevap;

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: renkler.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(mesaj, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(
              "Mikrofonla 'evet' ya da 'vazgeç' de diyebilirsiniz.",
              style: TextStyle(fontSize: 12, color: renkler.onSecondaryContainer),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: aktif ? () => onCevap('Vazgeç') : null,
                  child: const Text('Vazgeç'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: aktif ? () => onCevap('Evet') : null,
                  child: const Text('Onayla'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Giriş alanının üstündeki örnek komutlar; dokununca mesaj gönderilir
class _OneriCipleri extends StatelessWidget {
  const _OneriCipleri({required this.oneriler, required this.aktif, required this.onSecildi});

  final List<String> oneriler;
  final bool aktif; // yanıt beklenirken çipler pasif
  final ValueChanged<String> onSecildi;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          for (final oneri in oneriler)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ActionChip(
                label: Text(oneri),
                onPressed: aktif ? () => onSecildi(oneri) : null,
              ),
            ),
        ],
      ),
    );
  }
}
