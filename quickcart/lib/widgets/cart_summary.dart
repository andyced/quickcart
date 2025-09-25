import 'package:flutter/material.dart';

class CartSummary extends StatelessWidget {
  final double total;
  final VoidCallback onCheckout;
  final String buttonLabel;

  const CartSummary({
    super.key,
    required this.total,
    required this.onCheckout,
    this.buttonLabel = 'Proceder al pago',
  });

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFFFFF7FA);
    const bubblePink = Color(0xFFFFA7C4);

    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: surface,
          boxShadow: [
            BoxShadow(color: Color(0x1F000000), blurRadius: 16, offset: Offset(0, -4)),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total', style: TextStyle(color: Colors.black54)),
                const SizedBox(height: 2),
                Text('L ${total.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ],
            ),
            const Spacer(),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: bubblePink,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              ),
              onPressed: onCheckout,
              icon: const Icon(Icons.payment_rounded),
              label: const Text('Proceder al pago',
                  style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}
