import 'package:flutter/material.dart';

import '../models/islem.dart';
import '../utils/bicim.dart';

/// Bir hesap işleminin satırı. Hesap detayı, Aylık Harcama ve yönetici ekranları ortak kullanır.
class IslemSatiri extends StatelessWidget {
  const IslemSatiri({
    super.key,
    required this.islem,
    this.paraBirimi = 'TRY',
    this.ustBilgi,
    this.onTap,
  });

  final Islem islem;
  final String paraBirimi;

  // Yönetici ekranları için: tarihin önünde gösterilir (müşteri adı). Verilmezse satır eskisi gibi.
  final String? ustBilgi;

  // Verilirse satır dokunulabilir olur (yönetici: müşteri detayına git)
  final VoidCallback? onTap;

  // İşlem türüne göre simge
  IconData get _simge => switch (islem.islemTuru) {
    'GelenTransfer' => Icons.south_west,   // ↙ içeri
    'KartBorcOdeme' => Icons.credit_card,
    _ => Icons.north_east,                 // ↗ dışarı
  };

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    // Gelen yeşil +, diğerleri kırmızı − (web'deki hesap hareketleri ile aynı).
    // İptal edilen ve onay bekleyen işlemler bakiyeyi etkilemez: gri ve işaretsiz gösterilir.
    final notr = islem.durum == 'IptalEdildi' || islem.durum == 'Beklemede';
    final renk = notr
        ? renkler.onSurfaceVariant
        : islem.gelenMi
            ? Colors.green.shade700
            : renkler.error;
    final isaret = notr ? '' : (islem.gelenMi ? '+' : '-');

    // ListTile: [leading] [title / subtitle] [trailing] düzenini hazır verir
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: renkler.primaryContainer,
        child: Icon(_simge, size: 20),
      ),
      // ?? : açıklama boşsa tür adını göster
      title: Text(islem.aciklama ?? islem.turAdi, maxLines: 1, overflow: TextOverflow.ellipsis),
      // Wrap: sığmazsa alt satıra geçer, dar ekranda taşma olmaz
      subtitle: Wrap(
        spacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (ustBilgi != null)
            Text(ustBilgi!, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(Bicim.tarih(islem.tarih)),
          if (islem.sesliMi) const _Etiket(metin: 'Sesli', ikon: Icons.mic),
          if (!islem.tamamlandiMi) _Etiket(metin: islem.durumAdi, ikon: Icons.info_outline),
        ],
      ),
      trailing: Text(
        '$isaret${Bicim.para(islem.tutar, paraBirimi)}',
        style: TextStyle(color: renk, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// İşlem satırındaki küçük bilgi etiketi ("Sesli", "İptal Edildi")
class _Etiket extends StatelessWidget {
  const _Etiket({required this.metin, required this.ikon});

  final String metin;
  final IconData ikon;

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: renkler.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min, // sadece içeriği kadar yer kapla
        children: [
          Icon(ikon, size: 12),
          const SizedBox(width: 3),
          Text(metin, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}
