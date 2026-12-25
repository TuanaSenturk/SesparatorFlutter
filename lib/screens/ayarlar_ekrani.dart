import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/yonetici_kayit_servisi.dart';
import '../utils/bicim.dart';
import '../widgets/cikis_butonu.dart';
import '../widgets/hata_gorunumu.dart';

/// Yönetici paneli 4. sekme: günlük sesli işlem limiti.
class AyarlarEkrani extends StatefulWidget {
  const AyarlarEkrani({super.key});

  @override
  State<AyarlarEkrani> createState() => _AyarlarEkraniState();
}

class _AyarlarEkraniState extends State<AyarlarEkrani> {
  final _servis = YoneticiKayitServisi();
  final _formAnahtari = GlobalKey<FormState>();
  final _limitKutusu = TextEditingController();

  late Future<int> _limit; // sunucuda kayıtlı değer
  bool _kaydediliyor = false;

  @override
  void initState() {
    super.initState();
    _limit = _limitiGetir();
  }

  @override
  void dispose() {
    _limitKutusu.dispose();
    super.dispose();
  }

  // Gelen değeri kutuya da yazar
  Future<int> _limitiGetir() async {
    final limit = await _servis.limitGetir();
    _limitKutusu.text = '$limit';
    return limit;
  }

  void _tekrarDene() => setState(() {
    _limit = _limitiGetir();
  });

  // Web'deki LimitAyariModeli ile aynı kural
  String? _dogrula(String? metin) {
    final limit = int.tryParse(metin ?? '');
    if (limit == null) return 'Bir tutar girin.';
    if (limit < 1 || limit > 1000000) return 'Limit 1 ile 1.000.000 TL arasında olmalı.';
    return null;
  }

  Future<void> _kaydet() async {
    if (!_formAnahtari.currentState!.validate()) return;
    final yeniLimit = int.parse(_limitKutusu.text);
    FocusScope.of(context).unfocus(); // klavyeyi kapat

    setState(() => _kaydediliyor = true);
    try {
      final mesaj = await _servis.limitKaydet(yeniLimit);
      if (!mounted) return;
      setState(() {
        _limit = Future.value(yeniLimit); // "Kayıtlı limit" satırı güncellensin
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mesaj)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _kaydediliyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final yazi = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar'), actions: const [CikisButonu()]),
      body: FutureBuilder<int>(
        future: _limit,
        builder: (context, durum) {
          if (durum.connectionState == ConnectionState.waiting && !durum.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (durum.hasError) {
            return HataGorunumu(mesaj: '${durum.error}', onTekrarDene: _tekrarDene);
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Günlük transfer limiti', style: yazi.titleMedium),
              const SizedBox(height: 8),
              Text(
                'Bir müşterinin bir günde gönderebileceği toplam tutar. Sesli asistan ve '
                    'Para Gönder formu birlikte sayılır; kart borcu ödemeleri sayılmaz.',
                style: yazi.bodySmall,
              ),
              const SizedBox(height: 16),
              Text('Kayıtlı limit: ${Bicim.para(durum.data!.toDouble())}'),
              const SizedBox(height: 12),
              Form(
                key: _formAnahtari,
                child: TextFormField(
                  controller: _limitKutusu,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly], // sadece rakam
                  maxLength: 7, // 1.000.000 en fazla 7 hane
                  decoration: const InputDecoration(
                    labelText: 'Yeni limit',
                    suffixText: 'TL',
                    border: OutlineInputBorder(),
                    counterText: '',
                  ),
                  validator: _dogrula,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _kaydediliyor ? null : _kaydet, // kaydedilirken düğme kapalı
                icon: _kaydediliyor
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.check),
                label: const Text('Kaydet'),
              ),
            ],
          );
        },
      ),
    );
  }
}