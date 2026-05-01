import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../shared/models/order_model.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String generateOrderNumber() {
    final random = Random().nextInt(9000) + 1000;
    final time = DateTime.now().millisecondsSinceEpoch;
    return "WM-${time.toString().substring(7)}-$random";
  }

  /// =========================
  /// 🧺 CORE ORDER CREATION ENGINE
  /// =========================
  Future<void> _createOrder({
    required String service,
    required int quantity,
    required DateTime pickupDate,
    required String pickupSlot,
    required String address,
    required double totalPrice,
    required String laundryId,
    bool isReorder = false,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception("User not authenticated");
    }

    /// 🔒 VALIDATION
    if (service.trim().isEmpty) {
      throw Exception("Service is required");
    }

    if (quantity <= 0) {
      throw Exception("Invalid quantity");
    }

    if (totalPrice <= 0) {
      throw Exception("Invalid price");
    }

    if (address.trim().isEmpty) {
      throw Exception("Address required");
    }

    if (pickupSlot.trim().isEmpty) {
      throw Exception("Pickup slot required");
    }

    if (laundryId.trim().isEmpty) {
      throw Exception("Invalid laundry selection");
    }

    try {
      ///  FETCH USER DATA
      final userDoc = await _firestore.collection("users").doc(user.uid).get();

      final userData = userDoc.data();

      ///  PRODUCTION-LIKE PREMIUM CHECK (MVP VERSION)
      bool isPremium = false;

      if (userData != null && userData["isPremium"] == true) {
        final expiry = userData["premiumExpiryDate"];

        if (expiry != null && expiry is Timestamp) {
          final expiryDate = expiry.toDate();

          // 👉 core logic (same as real apps conceptually)
          if (DateTime.now().isBefore(expiryDate)) {
            isPremium = true;
          }
        }
      }

      /// 💰 APPLY DISCOUNT (TOTAL BASED)
      final double finalPrice = isPremium ? (totalPrice * 0.9) : totalPrice;

      /// 📦 DELIVERY LOGIC
      final deliveryDate = pickupDate.add(const Duration(days: 2));
      final orderNumber = generateOrderNumber();

      /// 🧾 CREATE ORDER
      await _firestore.collection("orders").add({
        "orderNumber": orderNumber,

        "userId": user.uid,
        "laundryId": laundryId,

        "service": service,
        "category": service,

        "quantity": quantity,

        "pickupDate": Timestamp.fromDate(pickupDate),
        "pickupSlot": pickupSlot,

        "deliveryDate": Timestamp.fromDate(deliveryDate),

        "address": address,

        /// 💰 PRICING
        "totalPrice": finalPrice,
        "originalPrice": totalPrice,
        "discountApplied": isPremium,

        /// 📊 STATUS
        "status": "Pending",
        "paymentStatus": "Pending",

        /// 🔁 META
        "isReorder": isReorder,
        "createdAt": FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception("Order processing failed. Please try again.");
    }
  }

  /// =========================
  /// 🧺 PLACE ORDER
  /// =========================
  Future<void> placeOrder({
    required String service,
    required int quantity,
    required DateTime pickupDate,
    required String pickupSlot,
    required String address,
    required double totalPrice,
    required String laundryId,
  }) async {
    return _createOrder(
      service: service,
      quantity: quantity,
      pickupDate: pickupDate,
      pickupSlot: pickupSlot,
      address: address,
      totalPrice: totalPrice,
      laundryId: laundryId,
    );
  }

  /// =========================
  /// 🔁 REORDER
  /// =========================
  Future<void> reorder({
    required String service,
    required int quantity,
    required DateTime pickupDate,
    required String pickupSlot,
    required String address,
    required double totalPrice,
    required String laundryId,
  }) async {
    return _createOrder(
      service: service,
      quantity: quantity,
      pickupDate: pickupDate,
      pickupSlot: pickupSlot,
      address: address,
      totalPrice: totalPrice,
      laundryId: laundryId,
      isReorder: true,
    );
  }

  /// =========================
  /// 🔁 REORDER FROM ORDER
  /// =========================
  Future<void> reorderFromOrder(OrderModel order) async {
    return _createOrder(
      service: order.service,
      quantity: order.quantity,
      pickupDate: order.pickupDate,
      pickupSlot: order.pickupSlot,
      address: order.address,
      totalPrice: order.totalPrice,
      laundryId: order.laundryId,
      isReorder: true,
    );
  }
}
