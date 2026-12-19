import '../models/anlasilamayan_komut.dart';
import '../models/konusma_kaydi.dart';
import '../models/sayfali_yanit.dart';
import 'api_servisi.dart';

/// Yönetici paneli: asistan konuşma kayıtları, anlaşılamayan komutlar ve sesli işlem limiti.
class YoneticiKayitServisi {
  final ApiServisi _api = ApiServisi();

  /// GET /api/yonetici/konusmalar?sadeceAnlasilamayan=true&arama=anne&sayfa=1
  Future<SayfaliYanit<KonusmaKaydi>> konusmalariGetir({
    bool sadeceAnlasilamayan = false,
    String arama = '',
    int sayfa = 1,
  }) async {
    final sorgu = Uri(queryParameters: {
      if (sadeceAnlasilamayan) 'sadeceAnlasilamayan': 'true',
      if (arama.isNotEmpty) 'arama': arama,
      'sayfa': '$sayfa',
    }).query;

    final veri = await _api.get('/api/yonetici/konusmalar?$sorgu');
    return SayfaliYanit.fromJson(veri as Map<String, dynamic>, KonusmaKaydi.fromJson);
  }

  /// GET /api/yonetici/anlasilamayan-komutlar (en sık olan başta, en fazla 100)
  Future<List<AnlasilamayanKomut>> anlasilamayanKomutlariGetir() async {
    final veri = await _api.get('/api/yonetici/anlasilamayan-komutlar') as List<dynamic>;
    return veri.map((oge) => AnlasilamayanKomut.fromJson(oge as Map<String, dynamic>)).toList();
  }

  /// GET /api/yonetici/ayarlar/limit -> { "gunlukSesliLimit": 10000 }
  Future<int> limitGetir() async {
    final veri = await _api.get('/api/yonetici/ayarlar/limit') as Map<String, dynamic>;
    return veri['gunlukSesliLimit'] as int;
  }

  /// PUT /api/yonetici/ayarlar/limit. Sunucunun "... kaydedildi." mesajını döndürür.
  /// Geçersiz değerde sunucu 400 döner; ApiServisi onu ApiHatasi'na çevirir.
  Future<String> limitKaydet(int limit) async {
    final veri = await _api.put('/api/yonetici/ayarlar/limit', {'gunlukSesliLimit': limit})
    as Map<String, dynamic>;
    return veri['mesaj'] as String? ?? 'Limit kaydedildi.';
  }
}