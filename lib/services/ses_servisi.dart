import 'package:http_parser/http_parser.dart';

import 'api_ayarlari.dart';
import 'api_servisi.dart';
import 'dart:typed_data';

/// Ses kaydını metne çevirir: POST /api/ses/metne-cevir
class SesServisi {
  final ApiServisi _api = ApiServisi();

  Future<String> metneCevir(String dosyaYolu) async {
    final veri = await _api.dosyaGonder(
      '/api/ses/metne-cevir',
      'ses',
      dosyaYolu,
      MediaType('audio', 'wav'),
      zamanAsimi: ApiAyarlari.asistanZamanAsimi, // sunucu Gemini'yi 30 sn'ye kadar bekleyebilir
    ) as Map<String, dynamic>;
    return veri['metin'] as String;
  }
  /// Metni sese çevirir: POST /api/ses/sese-cevir -> WAV baytları
  Future<Uint8List> seseCevir(String metin) {
    return _api.postBayt(
      '/api/ses/sese-cevir',
      {'metin': metin},
      zamanAsimi: ApiAyarlari.asistanZamanAsimi, // sunucu TTS modellerini sırayla deneyebilir
    );
  }
}
