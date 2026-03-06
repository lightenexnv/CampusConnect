import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../controllers/authcontroller.dart';

class Profile extends StatelessWidget {
  const Profile({super.key});

  @override
  Widget build(BuildContext context) {

    final User? user = FirebaseAuth.instance.currentUser;
    final DatabaseReference userRef =
    FirebaseDatabase.instance.ref("users/${user!.uid}");
    final controller = AuthController();
    final height = MediaQuery.of(context).size.height;


    return Scaffold(

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SafeArea(child:
            StreamBuilder(
                stream: userRef.onValue,
                builder: (context,AsyncSnapshot<DatabaseEvent> snapshot){
                  if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final data = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
                  String username = data["username"];
                  String branch = data["branch"];
                  String year = data["year"];

                  return Column(
                    children: [
                      SizedBox(height: height*0.01),
                      CircleAvatar(
                        radius: height*0.05,
                        backgroundColor: Colors.blue,
                        child: Text(
                          "NV",
                          style: TextStyle(
                            fontSize: height * 0.025,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: height*0.02),
                      Text(
                        username,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: height*0.01),
                      Text(
                        "${branch} · ${year}",
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [

                            _infoTile(
                              icon: Icons.email_outlined,
                              title: "Email",
                              value: user?.email ?? "No Email",
                            ),

                            const Divider(height: 1),

                            _infoTile(
                              icon: Icons.menu_book_outlined,
                              title: "Branch",
                              value: branch,
                            ),

                            const Divider(height: 1),

                            _infoTile(
                              icon: Icons.school_outlined,
                              title: "Year",
                              value: year,
                            ),
                            SizedBox(height: height*0.01),
                            SizedBox(
                              width: double.infinity,
                              height: height*0.06,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  _showProfileSetupSheet(context, user.uid, username, branch, year);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFE9EBF0),
                                  foregroundColor: Colors.black,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(Icons.edit, size: 18),
                                label: const Text("Edit Profile"),
                              ),
                            ),
                            SizedBox(height: height*0.01),
                            SizedBox(
                              width: double.infinity,
                              height: height*0.06,
                              child: OutlinedButton.icon(
                                onPressed: () {

                                  controller.logout();
                                  Get.offAllNamed('/auth');
                                },
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.red),
                                  foregroundColor: Colors.red,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(Icons.logout, size: 18),
                                label: const Text("Sign Out"),
                              ),
                            ),
                          ],
                        ),
                      ),

                    ],
                  );
                })

        ),
      )
    );
  }
}

Widget textWidget({
  required BuildContext context,
  required String text,
  double fsize = 0.02,
  Color fcolor = Colors.black,
  FontWeight fontWeight = FontWeight.bold,
}) {
  final height = MediaQuery.of(context).size.height;

  return Padding(
    padding: const EdgeInsets.only(left: 8),
    child: Text(
      text,
      style: TextStyle(
        fontSize: height * fsize,
        fontWeight: fontWeight,
        color: fcolor,
      ),
    ),
  );
}

Widget _infoTile({
  required IconData icon,
  required String title,
  required String value,
}) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.blue, size: 20),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        )
      ],
    ),
  );
}

void _showProfileSetupSheet(
    BuildContext context,
    String uid,
    String username,
    String branch,
    String year,
    ) {
  final height = MediaQuery.of(context).size.height;

  final nameCtrl = TextEditingController(text: username);
  final branchCtrl = TextEditingController(text: branch);
  final yearCtrl = TextEditingController(text: year);

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) {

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

                      await ref.update({
                        "username": nameCtrl.text.trim(),
                        "branch": branchCtrl.text.trim(),
                        "year": yearCtrl.text.trim(),
                        "email": FirebaseAuth.instance.currentUser?.email
                      });

                      Navigator.pop(context);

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