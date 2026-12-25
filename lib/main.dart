import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'screens/acilis_ekrani.dart';
import 'screens/giris_ekrani.dart';
import 'services/api_servisi.dart';
import 'services/token_deposu.dart';

// Ekranların dışından sayfa değiştirmek ve mesaj göstermek için anahtarlar
final _navigatorAnahtari = GlobalKey<NavigatorState>();
final _mesajAnahtari = GlobalKey<ScaffoldMessengerState>();
bool _yonlendiriliyor = false;

/// Oturum bitince token'ı siler ve girişe döner.
Future<void> _giriseYonlendir() async {
  if (_yonlendiriliyor) return; // aynı anda birkaç istek 401 alabilir
  _yonlendiriliyor = true;
  try {
    if (await TokenDeposu.oku() == null) return; // zaten çıkış yapılmış
    await TokenDeposu.sil();
    _navigatorAnahtari.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const GirisEkrani()),
          (_) => false, // geri tuşuyla eski ekranlara dönülemez
    );
    _mesajAnahtari.currentState
      ?..clearSnackBars()
      ..showSnackBar(const SnackBar(
        content: Text('Oturumunuz sona erdi. Lütfen tekrar giriş yapın.'),
      ));
  } finally {
    _yonlendiriliyor = false;
  }
}

// Uygulama buradan başlar. runApp, verilen widget'ı ekrana çizer.
// async: Türkçe tarih verisinin yüklenmesini bekleyebilmek için
Future<void> main() async {
  // DateFormat'ın 'tr_TR' ile çalışması için Türkçe ay/gün adlarını yükler.
  // Bu satır olmazsa ilk tarih biçimlendirmede LocaleDataException hatası alınır.
  await initializeDateFormatting('tr_TR');
  ApiServisi.oturumBitti = _giriseYonlendir;
  runApp(const SesparatorUygulamasi());
}

// StatelessWidget: kendi içinde değişen bir verisi olmayan widget.
class SesparatorUygulamasi extends StatelessWidget {
  const SesparatorUygulamasi({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp: tema, sayfa geçişleri (Navigator) gibi altyapıyı kurar.
    return MaterialApp(
      navigatorKey: _navigatorAnahtari,
      scaffoldMessengerKey: _mesajAnahtari,
      title: 'Sesparator',
      debugShowCheckedModeBanner: false, // sağ üstteki "DEBUG" şeridini gizler
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF4E73DF), // web'deki SB Admin mavisi
        useMaterial3: true,
      ),
      home: const AcilisEkrani(), // oturumu kontrol edip girişe ya da ana ekrana yönlendirir
    );
  }
}