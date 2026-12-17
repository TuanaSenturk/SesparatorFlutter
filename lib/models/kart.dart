/// API'den gelen kredi kartı. Web API'deki KartDto'nun karşılığı.
class Kart {
  const Kart({
    required this.id,
    required this.maskeliKartNo,
    required this.limit,
    required this.borc,
    required this.kullanilabilirLimit,
    required this.sonOdemeTarihi,
  });

  final int id;
  final String maskeliKartNo;
  final double limit;
  final double borc;
  final double kullanilabilirLimit;
  final DateTime sonOdemeTarihi;

  factory Kart.fromJson(Map<String, dynamic> json) {
    return Kart(
      id: json['id'] as int,
      maskeliKartNo: json['maskeliKartNo'] as String,
      limit: (json['limit'] as num).toDouble(),
      borc: (json['borc'] as num).toDouble(),
      kullanilabilirLimit: (json['kullanilabilirLimit'] as num).toDouble(),
      sonOdemeTarihi: DateTime.parse(json['sonOdemeTarihi'] as String),
    );
  }
}
