import '../models/kart.dart';
import 'api_servisi.dart';

/// Kartlarla ilgili API istekleri.
class KartServisi {
  final ApiServisi _api = ApiServisi();

  /// GET /api/kartlar -> `List<Kart>`
  Future<List<Kart>> kartlariGetir() async {
    final veri = await _api.get('/api/kartlar') as List<dynamic>;
    return veri.map((oge) => Kart.fromJson(oge as Map<String, dynamic>)).toList();
  }

  /// POST /api/kartlar/odeme { "tutar": 50 } -> sunucunun mesajı.
  /// Borçtan fazla tutar ya da yetersiz bakiye durumunda sunucu 400 döndürür, ApiHatasi fırlatılır.
  Future<String> borcOde(double tutar) async {
    final yanit = await _api.post('/api/kartlar/odeme', {'tutar': tutar});
    return yanit['mesaj'] as String;
  }
}
