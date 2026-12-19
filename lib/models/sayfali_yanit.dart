/// Web API'nin sayfalı listeleri (yönetici işlemleri, konuşma kayıtları) için ortak kalıp.
/// JSON: { "kayitlar": [...], "toplamKayit": 216, "toplamSayfa": 5, "sayfa": 1 }
class SayfaliYanit<T> {
  const SayfaliYanit({
    required this.kayitlar,
    required this.toplamKayit,
    required this.toplamSayfa,
    required this.sayfa,
  });

  final List<T> kayitlar;
  final int toplamKayit;
  final int toplamSayfa;
  final int sayfa; // sunucu geçersiz sayfayı geçerli aralığa çeker; gerçek sayfa budur

  bool get sonSayfaMi => sayfa >= toplamSayfa;

  /// donustur: listedeki her öğeyi modele çeviren fonksiyon (ör. YoneticiIslem.fromJson)
  factory SayfaliYanit.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) donustur,
  ) {
    return SayfaliYanit(
      kayitlar: (json['kayitlar'] as List<dynamic>)
          .map((oge) => donustur(oge as Map<String, dynamic>))
          .toList(),
      toplamKayit: json['toplamKayit'] as int,
      toplamSayfa: json['toplamSayfa'] as int,
      sayfa: json['sayfa'] as int,
    );
  }
}
