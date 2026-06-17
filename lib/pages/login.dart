// ignore_for_file: avoid_unnecessary_containers
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:travals_app/pages/home.dart';
import 'package:travals_app/pages/signup.dart';
import 'package:travals_app/services/database.dart';
import 'package:travals_app/services/shared_pref.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  bool _isPasswordVisible = false;
  String email = "", password = "", myname = "", myid = "", myimage = "";
  TextEditingController passwordController = new TextEditingController();
  TextEditingController mailController = new TextEditingController();

  userLogin() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      QuerySnapshot querySnapshot = await DatabaseMethods().getUserbyEmail(
        email,
      );

      myname = "${querySnapshot.docs[0]['Name']}";
      myid = "${querySnapshot.docs[0]['Id']}";
      myimage = "${querySnapshot.docs[0]['Image']}";

      await SharedpreferenceHelper().saveUserImage(myimage);
      await SharedpreferenceHelper().saveUserDisplayName(myname);
      await SharedpreferenceHelper().saveUserId(myid);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            "Login Successfully!",
            style: TextStyle(fontSize: 20.0, color: Colors.white),
          ),
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Home()),
      );
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException code: ${e.code}');
      if (e.code == 'user-not-found') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "No user found for that email.",
              style: TextStyle(fontSize: 18.0, color: Colors.black),
            ),
          ),
        );
      } else if (e.code == 'wrong-password') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Wrong password provided by user.",
              style: TextStyle(fontSize: 18.0, color: Colors.black),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Error: ${e.message}",
              style: TextStyle(fontSize: 18.0, color: Colors.black),
            ),
          ),
        );
      }
    } catch (e) {
      print('General Exception: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Unexpected error: $e",
            style: TextStyle(fontSize: 18.0, color: Colors.black),
          ),
        ),
      );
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
                "images/login.jpg",
                height: 320,
                width: MediaQuery.of(context).size.width,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(height: 10.0),
            Padding(
              padding: const EdgeInsets.only(left: 20.0),
              child: Text(
                "Login",
                style: TextStyle(color: Colors.white, fontSize: 40.0),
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
            SizedBox(height: 5.0),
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
                controller: mailController,
                cursorColor: Colors.white,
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
                controller: passwordController,
                cursorColor: Colors.white,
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
            SizedBox(height: 5.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 23.0),
                  child: Text(
                    "Forgot Password?",
                    style: TextStyle(
                      color: const Color.fromARGB(186, 255, 255, 255),
                      fontSize: 17.0,
                      fontFamily: "popins",
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.0),
            GestureDetector(
              onTap: () {
                if (mailController.text.isNotEmpty &&
                    passwordController.text.isNotEmpty) {
                  setState(() {
                    email = mailController.text;
                    password = passwordController.text;
                  });
                  userLogin();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "Please enter email and password.",
                        style: TextStyle(fontSize: 18.0, color: Colors.black),
                      ),
                    ),
                  );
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
                    "Sign In",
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
            SizedBox(height: 30.0),
            Center(
              child: Text(
                "Don't have an account?",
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
                  MaterialPageRoute(builder: (context) => SignUp()),
                );
              },
              child: Center(
                child: Text(
                  "Sign Up",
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
