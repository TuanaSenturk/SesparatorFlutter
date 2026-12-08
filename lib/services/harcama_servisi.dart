import '../models/harcama_ozeti.dart';
import 'api_servisi.dart';

/// Aylık harcama özeti isteği.
class HarcamaServisi {
  final ApiServisi _api = ApiServisi();

  /// GET /api/harcamalar?yil=2026&ay=10 -> HarcamaOzeti
  Future<HarcamaOzeti> getir(int yil, int ay) async {
    final veri = await _api.get('/api/harcamalar?yil=$yil&ay=$ay') as Map<String, dynamic>;
    return HarcamaOzeti.fromJson(veri);
  }
}
