import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String userId;
  final String laundryId;

  final String service;
  final int quantity;

  final DateTime pickupDate;
  final String pickupSlot;
  final DateTime? deliveryDate;

  final String address;
  final double totalPrice;

  final String status;
  final String paymentStatus;

  final String orderNumber;

  final bool isReorder;

  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.laundryId,
    required this.service,
    required this.quantity,
    required this.pickupDate,
    required this.pickupSlot,
    required this.address,
    required this.totalPrice,
    required this.status,
    required this.paymentStatus,
    required this.orderNumber,
    this.deliveryDate,
    this.createdAt,
    this.updatedAt,
    this.isReorder = false,
  });

  // =========================
  // 🔄 FROM FIRESTORE
  // =========================
  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;

    if (data == null) {
      throw Exception("Order document data is null");
    }

    return OrderModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      laundryId: data['laundryId'] ?? '',

      service: data['service'] ?? '',
      quantity: (data['quantity'] ?? 0) as int,

      pickupDate: data['pickupDate'] != null
          ? (data['pickupDate'] as Timestamp).toDate()
          : DateTime.now(),

      pickupSlot: data['pickupSlot'] ?? '',

      deliveryDate: data['deliveryDate'] != null
          ? (data['deliveryDate'] as Timestamp).toDate()
          : null,

      address: data['address'] ?? '',

      totalPrice: data['totalPrice'] != null
          ? (data['totalPrice'] as num).toDouble()
          : 0.0,

      status: data['status'] ?? 'Pending',
      paymentStatus: data['paymentStatus'] ?? 'Pending',

      orderNumber: data['orderNumber']?.toString() ?? '',

      isReorder: data['isReorder'] ?? false,

      createdAt: data['createdAt'] as Timestamp?,
      updatedAt: data['updatedAt'] as Timestamp?,
    );
  }

  // =========================
  // 🧺 CREATE ORDER MAP
  // =========================
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'laundryId': laundryId,

      'service': service,
      'quantity': quantity,

      'pickupDate': Timestamp.fromDate(pickupDate),
      'pickupSlot': pickupSlot,

      'deliveryDate':
      deliveryDate != null ? Timestamp.fromDate(deliveryDate!) : null,

      'address': address,
      'totalPrice': totalPrice,

      'status': status,
      'paymentStatus': paymentStatus,

      'orderNumber': orderNumber,
      'isReorder': isReorder,

      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  // =========================
  // 🔄 UPDATE ORDER MAP
  // =========================
  Map<String, dynamic> toUpdateMap() {
    return {
      'quantity': quantity,
      'pickupDate': Timestamp.fromDate(pickupDate),
      'pickupSlot': pickupSlot,

      'deliveryDate':
      deliveryDate != null ? Timestamp.fromDate(deliveryDate!) : null,

      'address': address,
      'totalPrice': totalPrice,

      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  // =========================
  // ✏️ COPY WITH (VERY USEFUL)
  // =========================
  OrderModel copyWith({
    int? quantity,
    DateTime? pickupDate,
    String? pickupSlot,
    DateTime? deliveryDate,
    String? address,
    double? totalPrice,
    String? status,
    String? paymentStatus,
  }) {
    return OrderModel(
      id: id,
      userId: userId,
      laundryId: laundryId,
      service: service,
      quantity: quantity ?? this.quantity,
      pickupDate: pickupDate ?? this.pickupDate,
      pickupSlot: pickupSlot ?? this.pickupSlot,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      address: address ?? this.address,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      orderNumber: orderNumber,
      isReorder: isReorder,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}