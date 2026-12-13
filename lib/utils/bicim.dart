import 'package:intl/intl.dart';

/// Web'deki Helpers/Bicim.cs ile aynı biçimler.
class Bicim {
  static final NumberFormat _sayi = NumberFormat('#,##0.00', 'tr_TR');
  static final DateFormat _tarih = DateFormat('dd.MM.yyyy HH:mm', 'tr_TR');
  static final DateFormat _saat = DateFormat('HH:mm', 'tr_TR');
  static final DateFormat _gun = DateFormat('dd.MM.yyyy', 'tr_TR');

  /// 71900 -> "71.900,00 TL"
  static String para(double tutar, [String paraBirimi = 'TRY']) {
    final metin = _sayi.format(tutar);
    return paraBirimi == 'TRY' ? '$metin TL' : '$metin $paraBirimi';
  }

  /// TR260099907181000301488803 -> "TR26 0099 9071 8100 0301 4888 03"
  static String iban(String iban) {
    final parcalar = <String>[];
    for (var i = 0; i < iban.length; i += 4) {
      final son = i + 4 < iban.length ? i + 4 : iban.length;
      parcalar.add(iban.substring(i, son));
    }
    return parcalar.join(' ');
  }

  /// 2026-09-14 20:00 -> "14.09.2026 20:00" (web'deki tarih biçimi ile aynı)
  static String tarih(DateTime tarih) => _tarih.format(tarih);

  /// 2026-11-12 14:05 -> "14:05" (sohbet balonlarındaki saat)
  static String saat(DateTime zaman) => _saat.format(zaman);

  /// 2026-12-20 -> "20.12.2026" (saat olmadan, ör. kartın son ödeme tarihi)
  static String gun(DateTime tarih) => _gun.format(tarih);
}