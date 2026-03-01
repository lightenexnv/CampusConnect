import 'package:flutter/material.dart';

class Profile extends StatelessWidget {
  const Profile({super.key});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SafeArea(child:
        Column(
          children: [
            SizedBox(height: height*0.01),
            CircleAvatar(
              radius: height*0.06,
              backgroundColor: Colors.blue,
              child: Center(child: textWidget(context: context, text: "NV",fcolor: Colors.white,fsize: 0.04)),
            ),
            CircleAvatar(
              radius: 40,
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
          ],
        )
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