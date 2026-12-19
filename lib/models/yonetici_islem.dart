import 'islem.dart';

/// Yönetici işlem listesindeki bir işlem. Web API'deki YoneticiIslemDto'nun karşılığı.
/// İşlemin kendisi Islem modelinde tutulur; böylece IslemSatiri, renkler ve Türkçe adlar aynen kullanılır.
class YoneticiIslem {
  const YoneticiIslem({
    required this.islem,
    required this.musteriId,
    required this.musteriAdSoyad,
    required this.hesapIban,
    required this.paraBirimi,
  });

  final Islem islem;
  final String musteriId;
  final String musteriAdSoyad;
  final String hesapIban;
  final String paraBirimi;

  factory YoneticiIslem.fromJson(Map<String, dynamic> json) {
    return YoneticiIslem(
      // Alan adları IslemDto ile aynı (id, islemTuru, tutar, tarih...); aliciIban gelmez, null kalır
      islem: Islem.fromJson(json),
      musteriId: json['musteriId'] as String,
      musteriAdSoyad: json['musteriAdSoyad'] as String,
      hesapIban: json['hesapIban'] as String,
      paraBirimi: json['paraBirimi'] as String,
    );
  }
}
