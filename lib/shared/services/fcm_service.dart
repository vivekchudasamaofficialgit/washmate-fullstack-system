import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../features/orders/presentation/order_detail_screen.dart';
import '../../shared/models/order_model.dart';

///  Global Navigator Key
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<
    ScaffoldMessengerState>();

class FCMService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  /// ================= INIT =================
  static Future<void> init() async {
    await _requestPermission();
    await _saveToken();
    _listenTokenRefresh();
    _setupForegroundListener();
    await _setupNotificationClickHandling();
  }

  /// ================= PERMISSION =================
  static Future<void> _requestPermission() async {
    await _messaging.requestPermission();
  }

  /// ================= SAVE TOKEN =================
  static Future<void> _saveToken() async {
    try {
      final token = await _messaging.getToken();

      if (kDebugMode) {
        debugPrint(" FCM TOKEN: $token");
      }

      final user = FirebaseAuth.instance.currentUser;

      if (user != null && token != null) {
        await FirebaseFirestore.instance.collection("users").doc(user.uid).set(
            {"fcmToken": token,}, SetOptions(merge: true));
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("FCM Token Error: $e");
      }
    }
  }

  /// ================= TOKEN REFRESH =================
  static void _listenTokenRefresh() {
    _messaging.onTokenRefresh.listen((newToken) async {
      final user = FirebaseAuth.instance.currentUser;

      if (kDebugMode) {
        debugPrint("🔄 FCM TOKEN REFRESHED: $newToken");
      }

      if (user != null) {
        await FirebaseFirestore.instance.collection("users").doc(user.uid).set(
            {"fcmToken": newToken,}, SetOptions(merge: true));
      }
    });
  }

  /// ================= FOREGROUND =================
  static void _setupForegroundListener() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final title = message.notification?.title ?? "Notification";
      final body = message.notification?.body ?? "";

      if (kDebugMode) {
        debugPrint("📩 $title - $body");
      }

      scaffoldMessengerKey.currentState?.showSnackBar(SnackBar(
        content: Text("$title\n$body"),
        backgroundColor: Colors.blue,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),),);
    });
  }

  /// ================= CLICK HANDLING =================
  static Future<void> _setupNotificationClickHandling() async {
    //  TERMINATED STATE
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();

    if (initialMessage != null) {
      _handleNavigation(initialMessage);
    }

    //  BACKGROUND STATE
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _handleNavigation(message);
    });
  }

  /// ================= NAVIGATION =================
  static Future<void> _handleNavigation(RemoteMessage message) async {
    try {
      final orderId = message.data['orderId'];

      if (orderId == null) return;

      final doc = await FirebaseFirestore.instance.collection("orders").doc(
          orderId).get();

      if (!doc.exists) return;

      final order = OrderModel.fromFirestore(doc);

      //  DELAY (IMPORTANT FIX)
      Future.delayed(const Duration(milliseconds: 500), () {
        navigatorKey.currentState?.push(
          MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order)),);
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Navigation Error: $e");
      }
    }
  }
}
