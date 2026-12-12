import 'asistan_yaniti.dart';

enum Gonderen { kullanici, asistan }

/// Sohbet ekranındaki bir balon. API'den gelmez, uygulama içinde tutulur.
class SohbetMesaji {
  SohbetMesaji({
    required this.gonderen,
    required this.metin,
    this.hata = false,
    this.bekleyenTransfer,
    this.eylem,
    DateTime? zaman,
  }) : zaman = zaman ?? DateTime.now();

  /// Kullanıcının yazdığı mesaj
  SohbetMesaji.kullanici(String metin) : this(gonderen: Gonderen.kullanici, metin: metin);

  /// Asistanın yanıtı (onay bekleyen transfer ya da ilgili ekrana giden düğme varsa onunla birlikte)
  SohbetMesaji.asistan(String metin, {BekleyenTransfer? bekleyenTransfer, MesajEylemi? eylem})
    : this(gonderen: Gonderen.asistan, metin: metin, bekleyenTransfer: bekleyenTransfer, eylem: eylem);

  /// Bağlantı / sunucu hatası (kırmızı balon)
  SohbetMesaji.hata(String metin) : this(gonderen: Gonderen.asistan, metin: metin, hata: true);

  final Gonderen gonderen;
  final String metin;
  final DateTime zaman;
  final bool hata;
  final BekleyenTransfer? bekleyenTransfer; // varsa balonun içinde özet kart çizilir
  final MesajEylemi? eylem;                 // varsa balonun altında ilgili ekranı açan düğme çizilir

  bool get kullanicidanMi => gonderen == Gonderen.kullanici;
}

/// Asistan balonundaki düğmenin açacağı ekran
sealed class MesajEylemi {
  const MesajEylemi();
}

/// "Harcama özetini aç": asistanın cevap verdiği ay açılır
class HarcamaOzetiniAc extends MesajEylemi {
  const HarcamaOzetiniAc(this.yil, this.ay);

  final int yil;
  final int ay;
}

/// "Kayıtlı alıcılara git": sesle eklenen alıcı listede görünür
class KayitliAlicilaraGit extends MesajEylemi {
  const KayitliAlicilaraGit();
}
