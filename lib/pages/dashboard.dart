import 'package:campusconnect/pages/tasks.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../controllers/navcontroller.dart';

class Dashboard extends StatefulWidget {
  Dashboard({super.key});

  final NavController controller = Get.put(NavController());
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {


  final User? user = FirebaseAuth.instance.currentUser;
  final DatabaseReference eventsRef = FirebaseDatabase.instance.ref("events");
  late final DatabaseReference tasksRef =
  FirebaseDatabase.instance.ref("tasks/${user!.uid}");
  late final DatabaseReference ref =
  FirebaseDatabase.instance.ref("users/${user!.uid}");
  @override
  Widget build(BuildContext context) {

    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Material(
            color: Colors.white,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StreamBuilder(stream: ref.onValue, builder:
                  (context, AsyncSnapshot<DatabaseEvent> snapshot){
                    if(!snapshot.hasData || snapshot.data!.snapshot.value == null){
                      return CircularProgressIndicator();
                    }

                    final data = Map<String,dynamic>.from(snapshot.data!.snapshot.value as Map);
                    String username = (data["username"] ?? "User,").toString().split(" ").first;

                    return textWidget(context: context, text: "Hi $username,", fsize: 0.05);
                  }),
                  SizedBox(height: height * 0.005),
                  textWidget(
                      context: context,
                      text: "Here is your Campus overview",
                      fcolor: Colors.grey),
                  SizedBox(height: height * 0.02),

                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: StreamBuilder(stream: tasksRef.onValue,
                                  builder: (context,AsyncSnapshot<DatabaseEvent> snapshot){
                                    int taskcount = 0;
                                    if(snapshot.connectionState== ConnectionState.waiting){
                                      return overviewCard(context, Icons.check,
                                          Colors.blue, "0", "Total Tasks");
                                    }
                                    if(snapshot.hasData && snapshot.data!.snapshot.value!= null){
                                      taskcount = snapshot.data!.snapshot.children.length;
                                    }
                                    return overviewCard(context, Icons.check,
                                        Colors.blue, taskcount.toString(), "Total Tasks");
                                  })
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: StreamBuilder(stream: tasksRef.onValue,
                                builder: (context, AsyncSnapshot<DatabaseEvent> snapshot){
                              int completed = 0;
                              if(snapshot.hasData && snapshot.data!.snapshot.value != null){
                                for (var task in snapshot.data!.snapshot.children){
                                  final status = task.child("status").value??"pending";
                                  if(status=="completed"){
                                    completed++;
                                  }
                                }
                              }
                              return overviewCard(
                                context,
                                Icons.check_circle_outline,
                                Colors.green,
                                completed.toString(),
                                "Completed",
                              );

                                })
                          ),
                        ],
                      ),
                      SizedBox(height: height * 0.015),
                      Row(
                        children: [
                          Expanded(
                            child: StreamBuilder(stream: eventsRef.onValue,
                                builder: (context,AsyncSnapshot<DatabaseEvent> snapshot){
                              int eventcount = 0;
                              if(snapshot.connectionState== ConnectionState.waiting){
                                return overviewCard(
                                    context,
                                    Icons.calendar_month,
                                    Colors.orange,
                                    "0",
                                    "Upcoming Events");
                              }
                              if(snapshot.hasData && snapshot.data!.snapshot.value!= null){
                                eventcount = snapshot.data!.snapshot.children.length;
                              }
                              return overviewCard(
                                  context,
                                  Icons.calendar_month,
                                  Colors.orange,
                                  eventcount.toString(),
                                  "Upcoming Events");
                                })
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: StreamBuilder(stream: tasksRef.onValue,
                                builder: (context,AsyncSnapshot<DatabaseEvent> snapshot){
                                  int pending = 0;
                                  if(snapshot.hasData && snapshot.data!.snapshot.value != null){
                                    for(var task in snapshot.data!.snapshot.children){
                                      final status = task.child("status").value??"pending";
                                      if(status=="pending"){
                                        pending++;
                                      }
                                    }
                                  }

                                  return overviewCard(
                                      context,
                                      Icons.auto_graph_rounded,
                                      Colors.blueAccent,
                                      pending.toString(),
                                      "Pending");
                                }
                                )
                        )
                        ],
                      ),
                    ],
                  ),

                  SizedBox(height: height * 0.02),

                  Row(
                    children: [
                      Expanded(
                        child: textWidget(
                            context: context,
                            text: "Pending Tasks",
                            fontWeight: FontWeight.bold,
                            fsize: 0.025),
                      ),
                      IconButton(onPressed: (){
                        Get.find<NavController>().changeIndex(1);
                      }, icon: Icon(Icons.arrow_forward_ios)),
                    ],
                  ),

                  const SizedBox(height: 12),
              StreamBuilder<DatabaseEvent>(
                stream: tasksRef.onValue,
                builder: (context, snapshot) {

                  if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                    return const Center(child: Text("No Tasks"));
                  }

                  final children = snapshot.data!.snapshot.children
                      .where((task) {
                    final status = task.child("status").value?.toString() ?? "pending";
                    return status == "pending";
                  })
                      .toList();

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: children.length,
                    itemBuilder: (context, index) {

                      final task = children[index];

                      final title = task.child("title").value?.toString() ?? "";
                      final description = task.child("description").value?.toString() ?? "";
                      final deadline = task.child("deadline").value?.toString() ?? "";

                      return Card(
                        child: ListTile(
                          title: Text(title),
                          subtitle: Text(description),
                          trailing: Text("Due $deadline"),
                        ),
                      );
                    },
                  );
                },
              )

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget textWidget({
  required BuildContext context,
  required String text,
  double fsize = 0.015,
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

Widget overviewCard(BuildContext context, IconData icon, Color iconColor,
    String text, String subText) {
  final height = MediaQuery.of(context).size.height;

  return SizedBox(
    height: height * 0.2,
    child: Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              height: height * 0.055,
              width: height * 0.055,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: height * 0.035,
              ),
            ),
            Text(
              text,
              style: TextStyle(
                fontSize: height * 0.04,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              subText,
              style: TextStyle(
                color: Colors.grey,
                fontSize: height * 0.017,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
