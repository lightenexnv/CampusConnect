import 'package:flutter/material.dart';

class Events extends StatelessWidget {
  const Events({super.key});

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
                  textWidget(context: context, text: "Events", fsize: 0.05),
                  SizedBox(height: height * 0.005),
                  textWidget(
                      context: context,
                      text: "3 Events on campus",
                      fcolor: Colors.grey),

                  SizedBox(height: height * 0.02),

                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        padding: const EdgeInsets.all(16),

                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F6F8),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Column(
                                  children: [
                                    textWidget(context: context, text: "Gdg DevArc", fsize: 0.02),
                                    textWidget(context: context, text: "Gdg DevArc", fsize: 0.02)
                                  ],
                                )
                              ],
                            )
                          ],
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
