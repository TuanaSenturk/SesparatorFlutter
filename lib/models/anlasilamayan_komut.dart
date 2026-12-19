/// Anlaşılamayan komutlar listesindeki bir satır: aynı cümle kaç kez söylenmiş.
/// Web API'deki AnlasilamayanKomutSatiri'nin karşılığı.
class AnlasilamayanKomut {
  const AnlasilamayanKomut({
    required this.metin,
    required this.sayi,
    required this.hataSayisi,
    required this.sonTarih,
  });

  final String metin;
  final int sayi;       // toplam kaç kez
  final int hataSayisi; // bunların kaçında Gemini/servis hata verdi
  final DateTime sonTarih;

  factory AnlasilamayanKomut.fromJson(Map<String, dynamic> json) {
    return AnlasilamayanKomut(
      metin: json['metin'] as String,
      sayi: json['sayi'] as int,
      hataSayisi: json['hataSayisi'] as int,
      sonTarih: DateTime.parse(json['sonTarih'] as String),
    );
  }
}