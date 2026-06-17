import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:random_string/random_string.dart';
//import 'package:travals_app/pages/home.dart';
import 'package:travals_app/pages/login.dart';
import 'package:travals_app/services/database.dart';
import 'package:travals_app/services/shared_pref.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  bool _isPasswordVisible = false;
  String email = "", password = "", name = "";
  TextEditingController namecontroller = new TextEditingController();
  TextEditingController passwordcontroller = new TextEditingController();
  TextEditingController mailcontroller = new TextEditingController();

  registration() async {
    if (password != null &&
        namecontroller.text != "" &&
        mailcontroller.text != "") {
      try {
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);
        String id = randomAlphaNumeric(10);
        Map<String, dynamic> userInfoMap = {
          "Name": namecontroller.text,
          "Email": mailcontroller.text,
          "Image":
              "https://i.pinimg.com/736x/ba/b7/97/bab797971062c0659d2a5a1ed1c7d4cb.jpg",
          "Id": id,
        };
        await SharedpreferenceHelper().saveUserDisplayName(namecontroller.text);
        await SharedpreferenceHelper().saveUserEmail(mailcontroller.text);
        await SharedpreferenceHelper().saveUserId(id);
        await SharedpreferenceHelper().saveUserImage(
          "https://i.pinimg.com/736x/ba/b7/97/bab797971062c0659d2a5a1ed1c7d4cb.jpg",
        );

        await DatabaseMethods().addUserDetails(userInfoMap, id).then((value) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                "Registered Successfully!",
                style: TextStyle(fontSize: 20.0, color: Colors.white),
              ),
            ),
          );
          // Navigate to login page after registration
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Login()),
          );
        });
      } on FirebaseAuthException catch (e) {
        if (e.code == 'weak-password') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.orangeAccent,
              content: Text(
                "Password provided is too weak.",
                style: TextStyle(fontSize: 18.0),
              ),
            ),
          );
        } else if (e.code == 'email-already-in-use') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.orangeAccent,
              content: Text(
                "Account already exists",
                style: TextStyle(fontSize: 18.0),
              ),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.only(
                bottomRight: Radius.circular(150),
              ),
              child: Image.asset(
                "images/signup.jpg",
                height: 320,
                width: MediaQuery.of(context).size.width,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(height: 10.0),
            Padding(
              padding: const EdgeInsets.only(left: 20.0),
              child: Text(
                "Sign Up",
                style: TextStyle(color: Colors.white, fontSize: 40.0),
              ),
            ),
            SizedBox(height: 10.0),
            Padding(
              padding: const EdgeInsets.only(left: 20.0),
              child: Text(
                "Name",
                style: TextStyle(
                  color: const Color.fromARGB(186, 255, 255, 255),
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                  fontFamily: "popins",
                ),
              ),
            ),
            SizedBox(height: 10.0),
            Container(
              padding: EdgeInsets.only(left: 25.0),
              margin: EdgeInsets.only(left: 20.0, right: 20.0),
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color.fromARGB(174, 255, 255, 255),
                ),
                borderRadius: BorderRadius.circular(15.0),
              ),
              child: TextField(
                cursorColor: Colors.white,
                controller: namecontroller,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(border: InputBorder.none),
              ),
            ),
            SizedBox(height: 10.0),
            Padding(
              padding: const EdgeInsets.only(left: 20.0),
              child: Text(
                "Email",
                style: TextStyle(
                  color: const Color.fromARGB(186, 255, 255, 255),
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                  fontFamily: "popins",
                ),
              ),
            ),
            SizedBox(height: 10.0),
            Container(
              padding: EdgeInsets.only(left: 25.0),
              margin: EdgeInsets.only(left: 20.0, right: 20.0),
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color.fromARGB(174, 255, 255, 255),
                ),
                borderRadius: BorderRadius.circular(15.0),
              ),
              child: TextField(
                cursorColor: Colors.white,
                controller: mailcontroller,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(border: InputBorder.none),
              ),
            ),
            SizedBox(height: 15.0),
            Padding(
              padding: const EdgeInsets.only(left: 20.0),
              child: Text(
                "Password",
                style: TextStyle(
                  color: const Color.fromARGB(186, 255, 255, 255),
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                  fontFamily: "popins",
                ),
              ),
            ),
            SizedBox(height: 5.0),
            Container(
              padding: EdgeInsets.only(left: 25.0),
              margin: EdgeInsets.only(left: 20.0, right: 20.0),
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color.fromARGB(174, 255, 255, 255),
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: TextField(
                cursorColor: Colors.white,
                controller: passwordcontroller,
                obscureText: !_isPasswordVisible,
                obscuringCharacter: '●',
                style: TextStyle(color: Colors.white, fontSize: 18.0),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                  ),
                ),
              ),
            ),
            SizedBox(height: 20.0),
            GestureDetector(
              onTap: () {
                if (passwordcontroller.text != "" &&
                    namecontroller.text != "" &&
                    mailcontroller.text != "") {
                  setState(() {
                    name = namecontroller.text;
                    email = mailcontroller.text;
                    password = passwordcontroller.text;
                  });
                  registration();
                }
              },
              child: Container(
                height: 45.0,
                margin: EdgeInsets.only(left: 20.0, right: 20.0),
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  color: Color(0xfffc9502),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Center(
                  child: Text(
                    "Sign Up",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 24.0,
                      fontWeight: FontWeight.bold,
                      fontFamily: "popins",
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 15.0),
            Center(
              child: Text(
                "Already have an account?",
                style: TextStyle(
                  color: const Color.fromARGB(173, 255, 255, 255),
                  fontSize: 17.0,
                  fontWeight: FontWeight.w500,
                  fontFamily: "popins",
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Login()),
                );
              },
              child: Center(
                child: Text(
                  "Sign In",
                  style: TextStyle(
                    color: Color(0xfffc9502),
                    fontSize: 20.0,
                    fontWeight: FontWeight.bold,
                    fontFamily: "popins",
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
