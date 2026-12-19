import 'package:intl/intl.dart';

import '../models/sayfali_yanit.dart';
import '../models/yonetici_islem.dart';
import '../models/yonetici_musteri.dart';
import 'api_servisi.dart';

/// Yönetici paneli: müşteri listesi ve işlem izleme istekleri (JWT, Yonetici rolü).
class YoneticiServisi {
  final ApiServisi _api = ApiServisi();
  static final DateFormat _gun = DateFormat('yyyy-MM-dd'); // API'nin beklediği tarih biçimi

  /// GET /api/yonetici/kullanicilar?arama=koç
  Future<List<YoneticiMusteri>> musterileriGetir({String arama = ''}) async {
    final sorgu = arama.isEmpty ? '' : '?${Uri(queryParameters: {'arama': arama}).query}';
    final veri = await _api.get('/api/yonetici/kullanicilar$sorgu') as List<dynamic>;
    return veri.map((oge) => YoneticiMusteri.fromJson(oge as Map<String, dynamic>)).toList();
  }

  /// GET /api/yonetici/kullanicilar/{id}
  Future<YoneticiMusteriDetay> musteriDetayGetir(String id) async {
    final veri = await _api.get('/api/yonetici/kullanicilar/${Uri.encodeComponent(id)}');
    return YoneticiMusteriDetay.fromJson(veri as Map<String, dynamic>);
  }

  /// GET /api/yonetici/islemler?baslangicTarihi=2026-12-01&kanal=Ses&durum=Tamamlandi&sayfa=2
  /// Boş bırakılan filtreler gönderilmez. Bitiş günü sunucuda dahil sayılır.
  Future<SayfaliYanit<YoneticiIslem>> islemleriGetir({
    DateTime? baslangic,
    DateTime? bitis,
    String? kanal,
    String? durum,
    int sayfa = 1,
  }) async {
    // Uri: Türkçe karakter ve boşlukları adrese uygun hâle getirir
    final sorgu = Uri(queryParameters: {
      if (baslangic != null) 'baslangicTarihi': _gun.format(baslangic),
      if (bitis != null) 'bitisTarihi': _gun.format(bitis),
      'kanal': ?kanal, // ?değer: null ise bu satır hiç eklenmez
      'durum': ?durum,
      'sayfa': '$sayfa',
    }).query;

    final veri = await _api.get('/api/yonetici/islemler?$sorgu');
    return SayfaliYanit.fromJson(veri as Map<String, dynamic>, YoneticiIslem.fromJson);
  }
}
