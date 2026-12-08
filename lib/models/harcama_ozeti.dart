import 'islem.dart';

/// GET /api/harcamalar yanıtı. Web API'deki HarcamaOzetiDto'nun karşılığı.
/// Harcama: o ay tamamlanan giden transferler ve kart borcu ödemeleri.
class HarcamaOzeti {
  const HarcamaOzeti({
    required this.yil,
    required this.ay,
    required this.transferSayisi,
    required this.transferToplami,
    required this.kartOdemeToplami,
    required this.toplam,
    required this.enCokGonderilen,
    required this.enCokGonderilenTutar,
    required this.islemler,
  });

  final int yil;
  final int ay;
  final int transferSayisi;
  final double transferToplami;
  final double kartOdemeToplami;
  final double toplam;
  final String? enCokGonderilen; // en çok para gönderilen kayıtlı alıcının takma adı, yoksa null
  final double enCokGonderilenTutar;
  final List<Islem> islemler;    // en yeni işlem en başta

  factory HarcamaOzeti.fromJson(Map<String, dynamic> json) {
    return HarcamaOzeti(
      yil: json['yil'] as int,
      ay: json['ay'] as int,
      transferSayisi: json['transferSayisi'] as int,
      // tutarlar JSON'da 0 (int) ya da 235.5 (double) gelebilir, ikisi de num
      transferToplami: (json['transferToplami'] as num).toDouble(),
      kartOdemeToplami: (json['kartOdemeToplami'] as num).toDouble(),
      toplam: (json['toplam'] as num).toDouble(),
      enCokGonderilen: json['enCokGonderilen'] as String?,
      enCokGonderilenTutar: (json['enCokGonderilenTutar'] as num).toDouble(),
      islemler: (json['islemler'] as List<dynamic>)
          .map((oge) => Islem.fromJson(oge as Map<String, dynamic>))
          .toList(),
    );
  }

  bool get bosMu => islemler.isEmpty;
}
