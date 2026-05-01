import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/models/order_model.dart';
import '../../payments/presentation/payment_screen.dart';
import '../data/order_service.dart';
import 'order_success_page.dart';

class OrderDetailScreen extends StatefulWidget {
  final OrderModel order;

  const OrderDetailScreen({super.key, required this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late int quantity;
  late DateTime pickupDate;
  late TextEditingController addressController;

  final OrderService _orderService = OrderService();

  bool isLoading = false;

  final List<String> statusFlow = [
    "Pending",
    "Confirmed",
    "In Progress",
    "Dispatched",
    "Delivered",
  ];

  double pricePerItem = 0;

  @override
  void initState() {
    super.initState();
    quantity = widget.order.quantity;
    pickupDate = widget.order.pickupDate;
    addressController = TextEditingController(text: widget.order.address);

    pricePerItem = widget.order.totalPrice / widget.order.quantity;
  }

  @override
  void dispose() {
    addressController.dispose();
    super.dispose();
  }

  double get totalPrice => quantity * pricePerItem;

  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ================= UPDATE =================
  Future<void> _updateOrder() async {
    try {
      await FirebaseFirestore.instance
          .collection("orders")
          .doc(widget.order.id)
          .update({
            "quantity": quantity,
            "pickupDate": Timestamp.fromDate(pickupDate),
            "address": addressController.text.trim(),
            "totalPrice": totalPrice,
            "updatedAt": FieldValue.serverTimestamp(),
          });
    } catch (e) {
      showError("Update failed");
    }
  }

  // ================= CHANGE DATE =================
  Future<void> _changeDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: pickupDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (picked != null && mounted) {
      setState(() => pickupDate = picked);
      await _updateOrder();
    }
  }

  // ================= CANCEL =================
  Future<void> _cancelOrder() async {
    await FirebaseFirestore.instance
        .collection("orders")
        .doc(widget.order.id)
        .update({
          "status": "Cancelled",
          "updatedAt": FieldValue.serverTimestamp(),
        });

    if (!mounted) return;
    Navigator.pop(context);
  }

  // ================= REORDER =================
  Future<void> _reorder(OrderModel order) async {
    await _orderService.reorderFromOrder(order);

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderSuccessPage(orderNumber: order.orderNumber),
      ),
    );
  }

  // ================= HELPERS =================

  Color statusColor(String status) {
    switch (status) {
      case "Pending":
        return Colors.orange;
      case "Confirmed":
        return Colors.blue;
      case "In Progress":
        return Colors.purple;
      case "Dispatched":
        return Colors.teal;
      case "Delivered":
        return Colors.green;
      case "Cancelled":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget buildCard(Widget child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget buildTimeline(String currentStatus) {
    if (currentStatus == "Cancelled") {
      return const Text("Order Cancelled", style: TextStyle(color: Colors.red));
    }

    int index = statusFlow.indexOf(currentStatus);

    return Column(
      children: List.generate(statusFlow.length, (i) {
        bool done = i <= index;

        return Row(
          children: [
            Icon(
              done ? Icons.check_circle : Icons.radio_button_unchecked,
              color: done ? Colors.green : Colors.grey,
            ),
            const SizedBox(width: 10),
            Text(statusFlow[i]),
          ],
        );
      }),
    );
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return Scaffold(
      appBar: AppBar(title: const Text("Order Details")),

      bottomNavigationBar: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("orders")
            .doc(widget.order.id)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox();

          final order = OrderModel.fromFirestore(snapshot.data!);

          if (order.status == "Confirmed" && order.paymentStatus != "Paid") {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentScreen(order: order),
                    ),
                  );
                },
                child: const Text("Pay Now"),
              ),
            );
          }

          if (order.status == "Delivered") {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: () => _reorder(order),
                child: const Text("Reorder"),
              ),
            );
          }

          return const SizedBox();
        },
      ),

      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("orders")
            .doc(widget.order.id)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final order = OrderModel.fromFirestore(snapshot.data!);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // SERVICE
              buildCard(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.service,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text("Order #${order.orderNumber}"),
                  ],
                ),
              ),

              // STATUS
              buildCard(
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: statusColor(order.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    order.status,
                    style: TextStyle(color: statusColor(order.status)),
                  ),
                ),
              ),

              // TIMELINE
              buildCard(buildTimeline(order.status)),

              //  QUANTITY CONTROL
              if (order.status == "Pending")
                buildCard(
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Quantity",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: quantity > 1
                                ? () {
                                    setState(() => quantity--);
                                    _updateOrder();
                                  }
                                : null,
                            icon: const Icon(Icons.remove),
                          ),
                          Text("$quantity"),
                          IconButton(
                            onPressed: () {
                              setState(() => quantity++);
                              _updateOrder();
                            },
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

              // DATE
              buildCard(
                ListTile(
                  title: const Text("Pickup Date"),
                  subtitle: Text(
                    DateFormat('yyyy-MM-dd').format(order.pickupDate),
                  ),
                  trailing: const Icon(Icons.edit),
                  onTap: order.status == "Pending" ? _changeDate : null,
                ),
              ),

              // ADDRESS
              buildCard(
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: "Address"),
                  enabled: order.status == "Pending",
                  onSubmitted: (_) => _updateOrder(),
                ),
              ),

              //  LIVE PRICE
              buildCard(
                Text(
                  "Total: ${formatter.format(totalPrice)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),

              if (order.status == "Pending")
                ElevatedButton(
                  onPressed: _cancelOrder,
                  child: const Text("Cancel Order"),
                ),
            ],
          );
        },
      ),
    );
  }
}
