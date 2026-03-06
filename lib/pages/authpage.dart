import 'package:campusconnect/pages/dashboard.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:campusconnect/controllers/authcontroller.dart';
import 'package:get/get.dart';

import '../controllers/navcontroller.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {

  bool _isPasswordVisible = false;
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final controller = AuthController();

  void login() async {
    try {
      final user = await controller.login(
          emailCtrl.text.trim(), passCtrl.text.trim());

      if (user != null) {
        Get.offAllNamed('/');
      }
    } catch (e) {
      Get.snackbar("Error", "Fix",
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  void signup() async {
    try {
      final user = await controller.register(emailCtrl.text.trim(), passCtrl.text.trim());

      if (user != null) {
        _showProfileSetupSheet(context, user.uid);
      }

      if (user != null) {
        Get.find<NavController>().changeIndex(1);
      }
    } catch (e) {
      Get.snackbar("Error", "Fix",
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  void logout() {
    controller.logout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Material(
        color: Colors.blue,
        child: SafeArea(
          child: DefaultTabController(
            length: 2,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  IconButton(
                    alignment: Alignment.centerLeft,
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => Dashboard())),
                  ),
                  const SizedBox(height: 40),
                  Container(
                    height: 48,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const TabBar(
                      indicator: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                        BorderRadius.all(Radius.circular(25)),
                      ),
                      labelColor: Colors.blue,
                      unselectedLabelColor: Colors.white,
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      tabs: [
                        Tab(text: "Login"),
                        Tab(text: "Signup"),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _loginTab(context),
                        _signupTab(context),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }


  Widget _loginTab(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "Login",
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 30),
          _inputField("Email", controller: emailCtrl),
          const SizedBox(height: 16),
          _inputField("Password",
              controller: passCtrl, isPassword: true),
          const SizedBox(height: 10),
          Hero(
            tag: 'auth-button',
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              child: InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: login,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Center(
                    child: Text(
                      "Login",
                      style: TextStyle(
                        color: Colors.blue,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _signupTab(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "Signup",
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 30),
          _inputField("Email", controller: emailCtrl),
          const SizedBox(height: 16),
          _inputField("Password",
              controller: passCtrl, isPassword: true),
          const SizedBox(height: 30),
          Hero(
            tag: 'auth-button',
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              child: InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: signup,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Center(
                    child: Text(
                      "Signup",
                      style: TextStyle(
                        color: Colors.blue,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField(String hint,
      {required TextEditingController controller,
        bool isPassword = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword ? !_isPasswordVisible : false,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white),
        filled: true,
        fillColor: Colors.white.withOpacity(0.2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
        contentPadding:
        const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        suffixIcon: isPassword
            ? IconButton(
          onPressed: () {
            setState(() {
              _isPasswordVisible =
              !_isPasswordVisible;
            });
          },
          icon: Icon(
            _isPasswordVisible
                ? Icons.visibility_off
                : Icons.visibility,
            color: Colors.white,
          ),
        )
            : null
      ),
    );
  }
}

void _showProfileSetupSheet(BuildContext context, String uid){ 
  final height = MediaQuery.of(context).size.height; 
  final nameCtrl = TextEditingController();
  final branchCtrl = TextEditingController();
  final yearCtrl = TextEditingController();

showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  builder: (context) {

    final height = MediaQuery.of(context).size.height;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(25),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  textWidget(
                    context: context,
                    text: "Complete Your Profile",
                    fsize: 0.025,
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  )
                ],
              ),

              SizedBox(height: height * 0.02),

              textWidget(context: context, text: "Name"),
              SizedBox(height: height * 0.015),

              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  hintText: "Enter your name",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              SizedBox(height: height * 0.02),

              textWidget(context: context, text: "Branch"),
              SizedBox(height: height * 0.015),

              TextField(
                controller: branchCtrl,
                decoration: InputDecoration(
                  hintText: "Enter branch",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              SizedBox(height: height * 0.02),

              textWidget(context: context, text: "Year"),
              SizedBox(height: height * 0.015),

              TextField(
                controller: yearCtrl,
                decoration: InputDecoration(
                  hintText: "Enter year",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              SizedBox(height: height * 0.02),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {

                    DatabaseReference ref =
                        FirebaseDatabase.instance.ref("users/$uid");

                    await ref.set({
                      "username": nameCtrl.text.trim(),
                      "branch": branchCtrl.text.trim(),
                      "year": yearCtrl.text.trim(),
                      "email": FirebaseAuth.instance.currentUser?.email
                    });

                    Navigator.pop(context);
                    Get.offAllNamed('/');

                  },
                  child: textWidget(
                    context: context,
                    text: "Save",
                    fcolor: Colors.white,
                  ),
                ),
              ),

              SizedBox(height: height * 0.02),
            ],
          ),
        ),
      ),
    );
  },
);
}