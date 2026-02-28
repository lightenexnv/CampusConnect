import 'package:campusconnect/controllers/navcontroller.dart';
import 'package:campusconnect/pages/profile.dart';
import 'package:campusconnect/pages/tasks.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'dashboard.dart';
import 'events.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final NavController controller = Get.put(NavController());

  final List<Widget> _pages = const [
    Dashboard(),
    Tasks(),
    Events(),
    Profile(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
      extendBody: true,
      body: _pages[controller.selectedIndex.value],
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: SizedBox(
                height: 60,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _navItem(Icons.home, 0),
                    _navItem(Icons.check_box_outlined, 1),
                    _navItem(Icons.calendar_today, 2),
                    _navItem(Icons.person, 3),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ));
  }

  Widget _navItem(IconData icon, int index) {
    return GestureDetector(
      onTap: () => controller.changeIndex(index),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Icon(
          icon,
          size: 26,
          color: controller.selectedIndex.value == index
              ? Colors.blue
              : Colors.grey,
        ),
      ),
    );
  }
}