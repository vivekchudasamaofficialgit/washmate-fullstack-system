import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../data/order_service.dart';
import 'order_success_page.dart';

class OrderScreen extends StatefulWidget {
  final String service;
  final String? existingOrderId;
  final String laundryId;

  const OrderScreen({
    super.key,
    required this.service,
    this.existingOrderId,
    required this.laundryId,
  });

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  int quantity = 1;
  DateTime? selectedDate;
  String? selectedSlot;
  TimeOfDay? customTime;

  final TextEditingController addressController = TextEditingController();
  final OrderService _orderService = OrderService();

  bool isLoading = false;

  final List<String> pickupSlots = [
    "9 AM - 11 AM",
    "11 AM - 1 PM",
    "1 PM - 3 PM",
    "3 PM - 5 PM",
  ];

  double get pricePerItem {
    switch (widget.service) {
      case "Wash & Fold":
        return 50;
      case "Ironing":
        return 30;
      case "Dry Clean":
        return 80;
      case "Pickup & Delivery":
        return 40;
      default:
        return 50;
    }
  }

  double get totalPrice => quantity * pricePerItem;

  bool isValidSlot() {
    if (selectedDate == null || selectedSlot == null) return false;

    final now = DateTime.now();

    final isToday =
        selectedDate!.year == now.year &&
        selectedDate!.month == now.month &&
        selectedDate!.day == now.day;

    if (isToday) {
      final parts = selectedSlot!.split(' ');

      int endHour = int.parse(parts[3]);
      final endPeriod = parts[4];

      if (endPeriod == "PM" && endHour != 12) endHour += 12;
      if (endPeriod == "AM" && endHour == 12) endHour = 0;

      return now.hour < endHour;
    }

    return true;
  }

  bool isValidCustomTime() {
    if (selectedDate == null || customTime == null) return false;

    final now = DateTime.now();

    final selectedDateTime = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      customTime!.hour,
      customTime!.minute,
    );

    return selectedDateTime.isAfter(now);
  }

  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (picked != null && mounted) {
      setState(() => selectedDate = picked);
    }
  }

  Future<void> pickCustomTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null && mounted) {
      setState(() {
        customTime = picked;
        selectedSlot = null;
      });
    }
  }

  // ================= MAIN =================
  Future<void> confirmOrder() async {
    if (isLoading) return;

    if (selectedDate == null) {
      showError("Select pickup date");
      return;
    }

    if (addressController.text.trim().isEmpty) {
      showError("Enter address");
      return;
    }

    if (selectedSlot == null && customTime == null) {
      showError("Select pickup time");
      return;
    }

    if (selectedSlot != null && !isValidSlot()) {
      showError("Invalid slot selected");
      return;
    }

    if (customTime != null && !isValidCustomTime()) {
      showError("Invalid custom time");
      return;
    }

    //  FIXED: Proper DateTime with time
    DateTime finalPickupDateTime;

    if (customTime != null) {
      finalPickupDateTime = DateTime(
        selectedDate!.year,
        selectedDate!.month,
        selectedDate!.day,
        customTime!.hour,
        customTime!.minute,
      );
    } else {
      int hour = 9;

      if (selectedSlot == "9 AM - 11 AM") hour = 9;
      if (selectedSlot == "11 AM - 1 PM") hour = 11;
      if (selectedSlot == "1 PM - 3 PM") hour = 13;
      if (selectedSlot == "3 PM - 5 PM") hour = 15;

      finalPickupDateTime = DateTime(
        selectedDate!.year,
        selectedDate!.month,
        selectedDate!.day,
        hour,
        0,
      );
    }

    setState(() => isLoading = true);

    try {
      if (widget.existingOrderId != null) {
        await FirebaseFirestore.instance
            .collection("orders")
            .doc(widget.existingOrderId)
            .update({
              "quantity": quantity,
              "pickupDate": Timestamp.fromDate(finalPickupDateTime),
              "pickupSlot": selectedSlot ?? customTime!.format(context),
              "address": addressController.text.trim(),
              "totalPrice": totalPrice,
              "updatedAt": FieldValue.serverTimestamp(),
            });
      } else {
        await _orderService.placeOrder(
          service: widget.service,
          quantity: quantity,
          pickupDate: finalPickupDateTime,
          pickupSlot: selectedSlot ?? customTime!.format(context),
          address: addressController.text.trim(),
          totalPrice: totalPrice,
          laundryId: widget.laundryId,
        );
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderSuccessPage(
            orderNumber: "WM-${DateTime.now().millisecondsSinceEpoch}",
          ),
        ),
      );
    } catch (e) {
      showError("Order failed");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Widget buildCard({required Widget child}) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.service)),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: isLoading ? null : confirmOrder,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : Text("Confirm Order • ₹$totalPrice"),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            buildCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Quantity",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: quantity > 1
                            ? () => setState(() => quantity--)
                            : null,
                        icon: const Icon(Icons.remove),
                      ),
                      Text("$quantity"),
                      IconButton(
                        onPressed: quantity < 20
                            ? () => setState(() => quantity++)
                            : null,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            buildCard(
              child: ListTile(
                title: const Text("Pickup Date"),
                subtitle: Text(
                  selectedDate == null
                      ? "Select date"
                      : selectedDate!.toString().split(' ')[0],
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: pickDate,
              ),
            ),
            buildCard(
              child: Wrap(
                spacing: 8,
                children: pickupSlots.map((slot) {
                  final selected = selectedSlot == slot;
                  return ChoiceChip(
                    label: Text(slot),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        selectedSlot = slot;
                        customTime = null;
                      });
                    },
                  );
                }).toList(),
              ),
            ),
            buildCard(
              child: ElevatedButton(
                onPressed: pickCustomTime,
                child: Text(
                  customTime == null
                      ? "Pick Custom Time"
                      : customTime!.format(context),
                ),
              ),
            ),
            buildCard(
              child: TextField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: "Pickup Address",
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
