import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

class Tasks extends StatefulWidget {
  const Tasks({super.key});

  @override
  State<Tasks> createState() => _TasksState();
}

class _TasksState extends State<Tasks> {
  final User? user = FirebaseAuth.instance.currentUser;

  late final DatabaseReference tasksRef =
  FirebaseDatabase.instance.ref("tasks/${user!.uid}");

  void _showAddTaskSheet(BuildContext context,
      {String? taskKey,
        String? oldTitle,
        String? oldDesc,
        String? oldDeadline}){
    final height = MediaQuery.of(context).size.height;
    final titleController =
    TextEditingController(text: oldTitle ?? "");
    final descController =
    TextEditingController(text: oldDesc ?? "");
    final deadlineController =
    TextEditingController(text: oldDeadline ?? "");

    showModalBottomSheet(
        isScrollControlled: true,
        context: context,
        builder: (context){
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                    top: Radius.circular(25)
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
                        textWidget(context: context, text: taskKey == null? "New Task": "Edit Task",
                            fsize: 0.025),
                        IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close)
                        )
                      ],
                    ),

                    SizedBox(height: height*0.02),

                    textWidget(context: context, text: "Task Title"),
                    SizedBox(height: height*0.015),
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                          hintText: "eg. Computer Assignment",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)
                          )
                      ),
                    ),

                    SizedBox(height: height*0.02),

                    textWidget(context: context, text: "Description"),
                    SizedBox(height: height*0.015),
                    TextField(
                      maxLines: 4,
                      controller: descController,
                      decoration: InputDecoration(
                          hintText: "Add Details",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)
                          )
                      ),
                    ),

                    SizedBox(height: height*0.02),

                    textWidget(context: context, text: "Deadline"),
                    SizedBox(height: height*0.015),
                    TextField(
                      controller: deadlineController,
                      readOnly: true,
                      decoration: InputDecoration(
                          hintText: "dd-mm-yyyy",
                          suffixIcon: const Icon(Icons.calendar_month),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)
                          )
                      ),
                      onTap: () async {
                        DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );

                        if(picked != null){
                          deadlineController.text =
                          "${picked.day}-${picked.month}-${picked.year}";
                        }
                      },
                    ),

                    SizedBox(height: height*0.02),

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
                            if (titleController.text.trim().isEmpty ||
                                descController.text.trim().isEmpty ||
                                deadlineController.text.trim().isEmpty) {

                              Get.snackbar(
                                "Error",
                                "All fields are required",
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: Colors.red,
                                colorText: Colors.white,
                              );

                              return;
                            }else{
                              if(taskKey==null){
                                await tasksRef.push().set({
                                  "title": titleController.text.trim(),
                                  "description": descController.text.trim(),
                                  "deadline": deadlineController.text.trim(),
                                  "createdAt": DateTime.now().toString(),
                                  "status": "pending",
                                });
                              }else{
                                await tasksRef.child(taskKey).update({
                                  "title": titleController.text.trim(),
                                  "description": descController.text.trim(),
                                  "deadline": deadlineController.text.trim(),
                                  "createdAt": DateTime.now().toString(),
                                });
                              }

                              Navigator.pop(context);
                            }

                          },
                          child: textWidget(
                              context: context,
                              text: taskKey==null?"Add Task":"Update Task",
                              fcolor: Colors.white
                          )
                      ),
                    )
                  ],
                ),
              ),
            ),
          );
        });
  }
  @override
  Widget build(BuildContext context) {

    final height = MediaQuery.of(context).size.height;
    return Scaffold(
        backgroundColor: Colors.white,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: FloatingActionButton(
          backgroundColor: Colors.blue,
          onPressed: (){
            _showAddTaskSheet(context);
          },
          child: const Icon(Icons.add),
        ),
      ),
      body: SafeArea(child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Material(
          color: Colors.white,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                textWidget(context: context, text: "Tasks", fsize: 0.05),
                SizedBox(height: height * 0.005),
                StreamBuilder<DatabaseEvent>(
                  stream: tasksRef.onValue,
                  builder: (context, snapshot) {

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return textWidget(
                        context: context,
                        text: "0 Tasks",
                        fcolor: Colors.grey,
                      );
                    }

                    if (!snapshot.hasData ||
                        snapshot.data!.snapshot.value == null) {
                      return textWidget(
                        context: context,
                        text: "0 Tasks",
                        fcolor: Colors.grey,
                      );
                    }

                    int eventCount =
                        snapshot.data!.snapshot.children.length;

                    return textWidget(
                      context: context,
                      text: "$eventCount Tasks",
                      fcolor: Colors.grey,
                    );
                  },
                ),
                SizedBox(height: height * 0.02),
                StreamBuilder<DatabaseEvent>(
                    stream: tasksRef.onValue,
                    builder: (context,AsyncSnapshot<DatabaseEvent> snapshot){
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                        return const Center(child: Text("No Tasks"));
                      }
                      final children = snapshot.data!.snapshot.children.toList();

                      children.sort((a,b){
                        final statusA = a.child("status").value.toString() ?? "pending";
                        final statusB = b.child("status").value.toString()??"pending";
                        if(statusA == statusB){
                          return 0;
                        }
                        if(statusA == "pending"){
                          return -1;
                        }
                        return 1;
                      });

                      return ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: snapshot.data!.snapshot.children.length,
                          itemBuilder: (context,index){
                            final task = children[index];
                            final taskKey =
                            task.key!;
                            final event = children[index];
                            final title = event.child('title').value;
                            final description = event.child('description').value;
                            final deadline = event.child('deadline').value;
                            final status = task.child("status").value?? "pending";
                            bool isCompleted = status == "completed";
                            return Dismissible(key: Key(taskKey),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                padding: EdgeInsets.symmetric(horizontal: 20),
                                alignment: Alignment.centerRight,
                                color: Colors.red,
                                child: Icon(Icons.delete,
                                color: Colors.white,),
                              ),
                                onDismissed: (_) async {
                                  await tasksRef.child(taskKey).remove();
                                },
                              child: Container(

                                  margin: const EdgeInsets.symmetric(vertical: 8),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Color(0xFFF5F6F8),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    children: [
                                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Text(
                                                      title.toString(),
                                                      style: TextStyle(
                                                        fontSize:
                                                        height * 0.02,
                                                        fontWeight:
                                                        FontWeight.bold,
                                                        decoration: isCompleted
                                                            ? TextDecoration
                                                            .lineThrough
                                                            : null,
                                                      ),),
                                                    ElevatedButton(
                                                      onPressed: isCompleted
                                                          ? () async {
                                                        await tasksRef.child(taskKey).update(
                                                            {
                                                              "status":"pending"
                                                            });
                                                      }
                                                          : () async {
                                                        await tasksRef.child(taskKey).update({
                                                          "status": "completed"
                                                        });
                                                      },
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: isCompleted?Colors.grey:Colors.blue,
                                                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius: BorderRadius.circular(30),
                                                        ),
                                                        elevation: 0,
                                                      ),
                                                      child: Text(isCompleted?"Completed":"Mark Done",
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    )
                                                  ],
                                                ),
                                                SizedBox(height: height*0.01),
                                                textWidget(context: context, text: description.toString(), fsize: 0.015, fcolor: Colors.grey),
                                                SizedBox(height: height*0.01),
                                                Divider(thickness: 1,color: Colors.grey,),
                                                SizedBox(height: height*0.01),
                                                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Icon(Icons.calendar_month, size: 16),
                                                        SizedBox(width: height*0.01),
                                                        textWidget(context: context, text: deadline.toString(),fsize: 0.02)
                                                      ],
                                                    ),
                                                    IconButton(onPressed: ()=> _showAddTaskSheet(context,taskKey: taskKey,
                                                        oldTitle: title.toString(),
                                                        oldDeadline: deadline.toString(),
                                                        oldDesc: description.toString()), icon: Icon(Icons.edit))
                                                  ],
                                                )

                                              ],
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                )
                            );
                          });
                    }
                )
              ],
            ),
          ),
        ),
      ))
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