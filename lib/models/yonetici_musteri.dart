import 'hesap.dart';
import 'yonetici_islem.dart';

/// Yönetici müşteri listesindeki bir satır. Web API'deki YoneticiKullaniciDto'nun karşılığı.
class YoneticiMusteri {
  const YoneticiMusteri({
    required this.id,
    required this.adSoyad,
    required this.eposta,
    required this.hesapSayisi,
    required this.toplamBakiye,
    required this.durum,
  });

  final String id;
  final String adSoyad;
  final String eposta;
  final int hesapSayisi;
  final double toplamBakiye; // TL hesapların toplamı
  final String durum;        // "Aktif", "GeciciKilit" veya "Kilitli" (web'deki rozetle aynı)

  factory YoneticiMusteri.fromJson(Map<String, dynamic> json) {
    return YoneticiMusteri(
      id: json['id'] as String,
      adSoyad: json['adSoyad'] as String,
      eposta: json['eposta'] as String,
      hesapSayisi: json['hesapSayisi'] as int,
      toplamBakiye: (json['toplamBakiye'] as num).toDouble(),
      durum: json['durum'] as String,
    );
  }

  bool get aktifMi => durum == 'Aktif';

  String get durumAdi => switch (durum) {
    'Kilitli' => 'Kilitli',
    'GeciciKilit' => 'Geçici kilit',
    'Aktif' => 'Aktif',
    _ => durum,
  };
}

/// Müşteri detayı: müşteri, hesapları ve son 20 işlemi (GET /api/yonetici/kullanicilar/{id})
class YoneticiMusteriDetay {
  const YoneticiMusteriDetay({
    required this.musteri,
    required this.hesaplar,
    required this.sonIslemler,
  });

  final YoneticiMusteri musteri;
  final List<Hesap> hesaplar;
  final List<YoneticiIslem> sonIslemler;

  factory YoneticiMusteriDetay.fromJson(Map<String, dynamic> json) {
    return YoneticiMusteriDetay(
      musteri: YoneticiMusteri.fromJson(json['kullanici'] as Map<String, dynamic>),
      hesaplar: (json['hesaplar'] as List<dynamic>)
          .map((oge) => Hesap.fromJson(oge as Map<String, dynamic>))
          .toList(),
      sonIslemler: (json['sonIslemler'] as List<dynamic>)
          .map((oge) => YoneticiIslem.fromJson(oge as Map<String, dynamic>))
          .toList(),
    );
  }
}
