import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'firebase_options.dart';
import 'routes/app_pages.dart';
import 'core/services/auth_service.dart';
import 'core/services/firestore_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Services
  await initServices();

  // Check initial auth state
  final initialRoute = FirebaseAuth.instance.currentUser != null ? Routes.HOME : Routes.LOGIN;

  runApp(MyApp(initialRoute: initialRoute));
}

Future<void> initServices() async {
  await Get.putAsync(() async => FirestoreService());
  await Get.putAsync(() async => AuthService());
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Firebase Auth Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Inter',
      ),
      initialRoute: initialRoute,
      getPages: AppPages.routes,
    );
  }
}
