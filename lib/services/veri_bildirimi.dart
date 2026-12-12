import 'package:flutter/foundation.dart';

/// Asistanla yapılan bir işlemden sonra açık duran sekmelere "verin değişti" haberi verir.
/// Sekmeler IndexedStack içinde canlı kaldığı için kendiliğinden yenilenmez.
/// Üste açılan ekranlar (Kayıtlı Alıcılar, Aylık Harcama) her açılışta veriyi baştan çektiği için gerekmez.
class VeriBildirimi {
  VeriBildirimi._(); // nesnesi oluşturulmaz, sadece static alanlar

  /// Bakiye değişti (transfer, kart borcu ödemesi): Hesaplarım dinler
  static final ValueNotifier<int> hesaplar = ValueNotifier(0);

  /// Kart borcu değişti: Kartlarım dinler
  static final ValueNotifier<int> kartlar = ValueNotifier(0);

  // Değer her seferinde artar; dinleyenler değerin kendisine değil, değiştiğine bakar
  static void hesaplarDegisti() => hesaplar.value++;

  static void kartlarDegisti() => kartlar.value++;
}
