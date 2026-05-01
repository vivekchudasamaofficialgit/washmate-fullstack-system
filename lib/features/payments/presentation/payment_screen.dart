import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../shared/models/order_model.dart';
import '../../orders/presentation/order_success_page.dart';

class PaymentScreen extends StatefulWidget {
  final OrderModel order;

  const PaymentScreen({super.key, required this.order});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool isLoading = false;

  Future<void> processPayment() async {
    setState(() => isLoading = true);

    try {
      //  Simulate delay
      await Future.delayed(const Duration(seconds: 2));

      await FirebaseFirestore.instance
          .collection("orders")
          .doc(widget.order.id)
          .update({
            "paymentStatus": "Paid",
            "paymentMethod": "Demo",
            "paidAt": Timestamp.now(),
            "updatedAt": FieldValue.serverTimestamp(),
          });

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              OrderSuccessPage(orderNumber: widget.order.orderNumber),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Payment failed")));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Payment 💳")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ORDER INFO
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    widget.order.service,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text("Order #${widget.order.orderNumber}"),
                  const SizedBox(height: 10),
                  Text(
                    "Amount: ₹${widget.order.totalPrice}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // PAYMENT BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : processPayment,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Pay Now"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
