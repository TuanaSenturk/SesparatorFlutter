/// Asistan konuşma kayıtlarındaki bir satır. Web API'deki YoneticiKonusmaDto'nun karşılığı.
class KonusmaKaydi {
  const KonusmaKaydi({
    required this.id,
    required this.tarih,
    required this.musteriId,
    required this.musteriAdSoyad,
    required this.soylenenMetin,
    required this.niyet,
    required this.islemBilgisi,
    required this.sonuc,
    required this.anlasilamadiMi,
  });

  final int id;
  final DateTime tarih;
  final String musteriId;
  final String musteriAdSoyad;
  final String soylenenMetin;
  final String? niyet;        // null: Gemini/servis hata verdi
  final String? islemBilgisi; // Gemini'nin çıkardığı işlem bilgisi (JSON metni)
  final String? sonuc;
  final bool anlasilamadiMi;  // niyet null ya da BILINMIYOR

  factory KonusmaKaydi.fromJson(Map<String, dynamic> json) {
    return KonusmaKaydi(
      id: json['id'] as int,
      // Islem modelindeki gibi: sonunda Z yok, yerel saat olarak okunur
      tarih: DateTime.parse(json['tarih'] as String),
      musteriId: json['musteriId'] as String,
      musteriAdSoyad: json['musteriAdSoyad'] as String,
      soylenenMetin: json['soylenenMetin'] as String,
      niyet: json['niyet'] as String?,
      islemBilgisi: json['islemBilgisi'] as String?,
      sonuc: json['sonuc'] as String?,
      anlasilamadiMi: json['anlasilamadiMi'] as bool,
    );
  }

  /// Web'deki Bicim.NiyetAdi ile aynı
  String get niyetAdi => switch (niyet) {
    null => 'Hata',
    'BAKIYE_SORGULA' => 'Bakiye sorgulama',
    'PARA_TRANSFERI' => 'Para transferi',
    'KART_BORCU_SORGULA' => 'Kart borcu sorgulama',
    'KART_BORCU_ODE' => 'Kart borcu ödeme',
    'AYLIK_HARCAMA' => 'Aylık harcama',
    'ALICI_EKLE' => 'Alıcı ekleme',
    'ONAY' => 'Onay',
    'IPTAL' => 'İptal',
    'BILINMIYOR' => 'Anlaşılamadı',
    _ => niyet!,
  };
}