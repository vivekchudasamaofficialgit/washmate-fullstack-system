import 'package:flutter/material.dart';

class OrderSuccessPage extends StatelessWidget {
  final String orderNumber;
  final VoidCallback? onViewOrder;

  const OrderSuccessPage({
    super.key,
    required this.orderNumber,
    this.onViewOrder,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ✅ ICON
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 80,
                ),
              ),

              const SizedBox(height: 30),

              // ✅ TITLE
              const Text(
                "Order Placed!",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              // ✅ SUBTITLE
              Text(
                "Your order has been placed successfully.\nWe’ll take care of your laundry.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 20),

              // ✅ ORDER NUMBER
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "Order ID: $orderNumber",
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // ✅ GO HOME
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  child: const Text("Go to Home"),
                ),
              ),

              const SizedBox(height: 10),

              // ✅ VIEW ORDER (SAFE CALLBACK)
              if (onViewOrder != null)
                TextButton(
                  onPressed: onViewOrder,
                  child: const Text("View Order"),
                ),
            ],
          ),
        ),
      ),
    );
  }
}