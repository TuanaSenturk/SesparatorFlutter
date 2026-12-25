import 'package:flutter/material.dart';

/// Liste boşken simge ve açıklama gösterir. HataGorunumu'nun boş liste karşılığı.
class BosDurum extends StatelessWidget {
  const BosDurum({super.key, required this.ikon, required this.mesaj});

  final IconData ikon;
  final String mesaj;

  @override
  Widget build(BuildContext context) {
    final renk = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 48, color: renk),
            const SizedBox(height: 12),
            Text(mesaj, textAlign: TextAlign.center, style: TextStyle(color: renk)),
          ],
        ),
      ),
    );
  }
}