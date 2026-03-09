import 'package:campusconnect/pages/authpage.dart';
import 'package:campusconnect/pages/dashboard.dart';
import 'package:campusconnect/pages/events.dart';
import 'package:campusconnect/pages/homepage.dart';
import 'package:campusconnect/pages/profile.dart';
import 'package:campusconnect/pages/tasks.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});


  @override
  Widget build(BuildContext context) {

    final user = FirebaseAuth.instance.currentUser;
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
      ),
        initialRoute: user == null ? '/auth' : '/',
      getPages: [
        GetPage(name: '/auth', page: () => const AuthPage()),
        GetPage(name: '/', page: () => HomePage()),
        GetPage(name: '/dashboard', page: () => Dashboard()),
        GetPage(name: '/tasks', page: () => const Tasks()),
        GetPage(name: '/events', page: () => Events()),
        GetPage(name: '/profile', page: () => const Profile()),
      ],
    );
  }
}
