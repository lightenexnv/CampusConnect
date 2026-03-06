import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Events extends StatefulWidget {
  const Events({super.key});

  @override
  State<Events> createState() => _EventsState();
}

class _EventsState extends State<Events> {

  final DatabaseReference eventsRef = FirebaseDatabase.instance.ref("events");
  final uid = FirebaseAuth.instance.currentUser!.uid;

  @override


  void _showAddTaskSheet(BuildContext context){
    final height = MediaQuery.of(context).size.height;
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final deadlineController = TextEditingController();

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
                        textWidget(context: context, text: "New Task", fsize: 0.025),
                        IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close)
                        )
                      ],
                    ),

                    SizedBox(height: height*0.02),

                    textWidget(context: context, text: "Title"),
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
                            }

                            await eventsRef.push().set({
                              "title": titleController.text.trim(),
                              "description": descController.text.trim(),
                              "deadline": deadlineController.text.trim(),
                              "createdAt": DateTime.now().toString(),
                            });

                            Navigator.pop(context);
                          },
                          child: textWidget(
                              context: context,
                              text: "Add Task",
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Material(
            color: Colors.white,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  textWidget(context: context, text: "Events", fsize: 0.05),
                  SizedBox(height: height * 0.005),

                StreamBuilder<DatabaseEvent>(
                  stream: eventsRef.onValue,
                  builder: (context, snapshot) {

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return textWidget(
                        context: context,
                        text: "0 Events on campus",
                        fcolor: Colors.grey,
                      );
                    }

                    if (!snapshot.hasData ||
                        snapshot.data!.snapshot.value == null) {
                      return textWidget(
                        context: context,
                        text: "0 Events on campus",
                        fcolor: Colors.grey,
                      );
                    }

                    int eventCount =
                        snapshot.data!.snapshot.children.length;

                    return textWidget(
                      context: context,
                      text: "$eventCount Events on campus",
                      fcolor: Colors.grey,
                    );
                  },
                ),

                  SizedBox(height: height * 0.02),

                  StreamBuilder<DatabaseEvent>(
                      stream: eventsRef.onValue,
                      builder: (context,AsyncSnapshot<DatabaseEvent> snapshot){
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                          return const Center(child: Text("No Events"));
                        }
                        final children = snapshot.data!.snapshot.children.toList();

                          return ListView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: snapshot.data!.snapshot.children.length,
                              itemBuilder: (context,index){
                                final event = children[index];
                                final title = event.child('title').value;
                                final description = event.child('description').value;
                                final deadline = event.child('deadline').value;
                                bool isJoined = false;
                                return Container(
                                  margin: const EdgeInsets.symmetric(vertical: 8),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F6F8),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    children: [
                                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                textWidget(context: context, text: title.toString(), fsize: 0.02),
                                                SizedBox(height: height*0.01),
                                                textWidget(context: context, text: description.toString(), fsize: 0.015, fcolor: Colors.grey),
                                                SizedBox(height: height*0.01),
                                                Divider(thickness: 1,color: Colors.grey,),
                                                SizedBox(height: height*0.01),
                                                Row(
                                                  children: [
                                                    Icon(Icons.calendar_month, size: 16),
                                                    SizedBox(width: height*0.01),
                                                    textWidget(context: context, text: deadline.toString(),fsize: 0.02)
                                                  ],
                                                )

                                              ],
                                            ),
                                          ),
                                          StreamBuilder<DatabaseEvent>(stream: FirebaseDatabase.instance.ref("users/$uid/joinedEvents/${event.key}").onValue,
                                            builder: (BuildContext context, AsyncSnapshot<dynamic> snapshot) {
                                              bool isJoined = snapshot.hasData &&
                                                  snapshot.data!.snapshot.value != null;
                                              return ElevatedButton(
                                                onPressed: isJoined ? null : () async {
                                                  final eventId = event.key;

                                                  DatabaseReference joinRef = FirebaseDatabase.instance.ref("users/$uid/joinedEvents/$eventId");
                                                  await joinRef.set({
                                                    "title": title,
                                                    "description": description,
                                                    "deadline": deadline,
                                                    "joinedAt": DateTime.now().toString(),
                                                  });
                                                  Get.snackbar(
                                                    "Success",
                                                    "You joined the event",
                                                    snackPosition: SnackPosition.BOTTOM,
                                                    backgroundColor: Colors.green,
                                                    colorText: Colors.white,
                                                  );
                                                },
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: isJoined?Colors.grey:Colors.blue,
                                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(30),
                                                  ),
                                                  elevation: 0,
                                                ),
                                                child: Text(isJoined? "Joined": "Join",
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              );
                                            })
                                        ],
                                      )
                                    ],
                                  ),
                                );
                              });
                        }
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