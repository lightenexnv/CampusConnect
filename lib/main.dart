import 'package:campusconnect/pages/dashboard.dart';
import 'package:campusconnect/pages/events.dart';
import 'package:campusconnect/pages/homepage.dart';
import 'package:campusconnect/pages/profile.dart';
import 'package:campusconnect/pages/tasks.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});


  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(

      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
      ),
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => HomePage()),
        GetPage(name: '/dashboard', page: () => const Dashboard()),
        GetPage(name: '/tasks', page: () => const Tasks()),
        GetPage(name: '/events', page: () => const Events()),
        GetPage(name: '/profile', page: () => const Profile()),
      ],
    );
  }
}
