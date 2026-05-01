import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/presentation/splash_screen.dart';
import 'features/logic/auth_manager.dart';
import 'shared/services/fcm_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/////////////////////////////////////////////////////////////
// 🔔 BACKGROUND HANDLER
/////////////////////////////////////////////////////////////
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

/////////////////////////////////////////////////////////////
// 🚀 MAIN
/////////////////////////////////////////////////////////////
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const AppInitializer());
}

/////////////////////////////////////////////////////////////
// 🧠 INITIALIZER (FCM + PRELOAD)
/////////////////////////////////////////////////////////////
class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  late Future<bool> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = _initializeApp();
  }

  Future<bool> _initializeApp() async {
    try {
      await FCMService.init(); // 🔔 FCM setup
      return true;
    } catch (e) {
      debugPrint("App Init Error: $e");
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _initFuture,
      builder: (context, snapshot) {
        // ⏳ Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }

        // ❌ Error
        if (snapshot.hasError || snapshot.data == false) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: Text(
                  "Failed to initialize app.\nPlease restart.",
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        // ✅ App ready
        return const MyApp();
      },
    );
  }
}

/////////////////////////////////////////////////////////////
// 🏠 MAIN APP
/////////////////////////////////////////////////////////////
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthManager())],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: "WashMate",
        debugShowCheckedModeBanner: false,

        ///////////////////////////////////////////////////////
        // 🎯 KEEP THIS — Splash handles auth routing
        ///////////////////////////////////////////////////////
        home: const SplashScreen(),

        ///////////////////////////////////////////////////////
        // 🎨 THEME
        ///////////////////////////////////////////////////////
        themeMode: ThemeMode.system,

        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: Colors.grey.shade50,

          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          cardTheme: CardThemeData(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),

        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.dark,
          ),
        ),
      ),
    );
  }
}
