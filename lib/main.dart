import 'package:campusconnect/pages/dashboard.dart';
import 'package:campusconnect/pages/events.dart';
import 'package:campusconnect/pages/homepage.dart';
import 'package:campusconnect/pages/profile.dart';
import 'package:campusconnect/pages/tasks.dart';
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
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
      ),
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => HomePage()),
        GetPage(name: '/dashboard', page: () => const Dashboard()),
        GetPage(name: '/tasks', page: () => const Tasks()),
        GetPage(name: '/events', page: () => Events()),
        GetPage(name: '/profile', page: () => const Profile()),
      ],
    );
  }
}
