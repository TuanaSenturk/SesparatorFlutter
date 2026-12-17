import 'package:flutter/material.dart';

import '../models/kart.dart';
import '../services/api_servisi.dart';
import '../services/kart_servisi.dart';
import '../services/veri_bildirimi.dart';
import '../utils/bicim.dart';

/// Kart borcu ödeme formu. Ödeme vadesiz hesaptan yapılır.
class KartBorcuOdeEkrani extends StatefulWidget {
  const KartBorcuOdeEkrani({super.key, required this.kart});

  final Kart kart;

  @override
  State<KartBorcuOdeEkrani> createState() => _KartBorcuOdeEkraniState();
}

class _KartBorcuOdeEkraniState extends State<KartBorcuOdeEkrani> {
  final _formKey = GlobalKey<FormState>();
  final _tutarKontrol = TextEditingController();
  final _kartServisi = KartServisi();
  bool _gonderiliyor = false;

  @override
  void dispose() {
    _tutarKontrol.dispose();
    super.dispose();
  }

  double? _tutarOku() => double.tryParse(_tutarKontrol.text.trim().replaceAll(',', '.'));

  void _mesajGoster(String mesaj, {bool hata = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(mesaj),
      backgroundColor: hata ? Theme.of(context).colorScheme.error : null,
    ));
  }

  Future<void> _ode() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _gonderiliyor = true;
    });
    try {
      final mesaj = await _kartServisi.borcOde(_tutarOku()!);
      if (!mounted) return;
      VeriBildirimi.hesaplarDegisti(); // vadesiz hesap bakiyesi düştü: Hesaplarım yenilensin
      _mesajGoster(mesaj);
      Navigator.of(context).pop(true); // Kartlarım yenilensin
    } on ApiHatasi catch (e) {
      if (mounted) _mesajGoster(e.mesaj, hata: true); // ör. bakiye yetersiz
    } finally {
      if (mounted) {
        setState(() {
          _gonderiliyor = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final kart = widget.kart;

    return Scaffold(
      appBar: AppBar(title: const Text('Kart Borcu Öde')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(kart.maskeliKartNo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Güncel borç: ${Bicim.para(kart.borc)}'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tutarKontrol,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Ödenecek tutar (TL)',
                border: OutlineInputBorder(),
              ),
              validator: (_) {
                final t = _tutarOku();
                if (t == null || t <= 0) return 'Geçerli bir tutar girin';
                if (t > kart.borc) return 'Borcunuzdan fazla ödeyemezsiniz (${Bicim.para(kart.borc)})';
                return null;
              },
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _gonderiliyor ? null : _ode,
              child: _gonderiliyor
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Öde'),
            ),
          ],
        ),
      ),
    );
  }
}
