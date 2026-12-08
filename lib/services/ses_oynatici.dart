import 'package:audioplayers/audioplayers.dart';
import 'ses_servisi.dart';

/// Asistanın yanıtını seslendirir: metni API'de sese çevirtir, audioplayers ile çalar.
class SesOynatici {
  final AudioPlayer _oynatici = AudioPlayer();
  final SesServisi _sesServisi = SesServisi();

  // Her seslendirmede ve durdurmada artar. Yoldaki eski istek yanıt geldiğinde
  // kendi numarasına bakar; numara değiştiyse (yeni komut verildi) sesi çalmaz.
  int _sira = 0;

  /// Hata olursa ApiHatasi fırlatır; mesajı ekran gösterir.
  Future<void> seslendir(String metin) async {
    await durdur(); // önceki ses varsa kes
    final benimSiram = _sira;

    final ses = await _sesServisi.seseCevir(metin);
    if (benimSiram != _sira) return; // bu arada yeni komut ya da mikrofon geldi

    await _oynatici.play(BytesSource(ses)); // baytları dosyaya yazmadan bellekten çalar
  }

  /// Çalan sesi keser ve yoldaki isteği geçersiz kılar.
  Future<void> durdur() async {
    _sira++;
    await _oynatici.stop();
  }

  void dispose() => _oynatici.dispose();
}