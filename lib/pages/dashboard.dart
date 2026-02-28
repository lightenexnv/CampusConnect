import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {

  final DatabaseReference eventsRef = FirebaseDatabase.instance.ref("events");
  @override
  Widget build(BuildContext context) {

    final List<Map<String, String>> tasks = [
      {
        "title": "Complete Data Structures Assignment",
        "date": "Mar 2"
      },
      {
        "title": "Prepare ML Presentation",
        "date": "Mar 5"
      },
      {
        "title": "Submit Flutter Project",
        "date": "Mar 7"
      },
      {
        "title": "Submit Flutter Project",
        "date": "Mar 7"
      },
    ];

    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Material(
            color: Colors.white,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  textWidget(context: context, text: "Hi User,", fsize: 0.05),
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
                            child: overviewCard(context, Icons.check,
                                Colors.blue, "4", "Total Tasks"),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: overviewCard(
                                context,
                                Icons.check_circle_outline,
                                Colors.green,
                                "1",
                                "Completed"),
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
                            child: overviewCard(
                                context,
                                Icons.auto_graph_rounded,
                                Colors.blueAccent,
                                "3",
                                "Pending"),
                          ),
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
                      const Icon(Icons.arrow_forward_ios),
                    ],
                  ),

                  const SizedBox(height: 12),

                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      return Card(
                        color: Colors.white,
                        child: ListTile(
                          leading: const Icon(Icons.circle,
                              color: Colors.blue, size: 12),
                          title: Text(tasks[index]["title"]!),
                          subtitle:
                          Text("Due ${tasks[index]["date"]!}"),
                        ),
                      );
                    },
                  ),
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
