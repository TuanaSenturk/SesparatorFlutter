import 'package:flutter/material.dart';

import '../models/yonetici_musteri.dart';

/// Müşterinin kilit durumu (web'deki rozetle aynı renkler): Kilitli kırmızı, Geçici kilit sarı, Aktif yeşil.
class MusteriDurumEtiketi extends StatelessWidget {
  const MusteriDurumEtiketi({super.key, required this.musteri});

  final YoneticiMusteri musteri;

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    final (arkaPlan, yazi, ikon) = switch (musteri.durum) {
      'Kilitli' => (renkler.errorContainer, renkler.onErrorContainer, Icons.lock),
      'GeciciKilit' => (Colors.amber.shade100, Colors.brown.shade800, Icons.lock_clock),
      _ => (Colors.green.shade100, Colors.green.shade900, Icons.check_circle),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: arkaPlan, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 12, color: yazi),
          const SizedBox(width: 4),
          Text(musteri.durumAdi, style: TextStyle(fontSize: 11, color: yazi)),
        ],
      ),
    );
  }
}
