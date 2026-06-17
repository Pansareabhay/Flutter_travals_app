// ignore_for_file: avoid_unnecessary_containers
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:travals_app/pages/add_page.dart';
import 'package:travals_app/pages/comment.dart';
import 'package:travals_app/pages/top_places.dart';
import 'package:travals_app/services/database.dart';
import 'dart:io';
import 'package:travals_app/services/shared_pref.dart';
import 'package:travals_app/widgets/app_drawer.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String? name, image, id;

  getthesharedpref() async {
    name = await SharedpreferenceHelper().getUserDisplayName();
    image = await SharedpreferenceHelper().getUserImage();
    id = await SharedpreferenceHelper().getUserId();
    setState(() {});
  }

  Stream? postStream;

  getontheload() async {
    await getthesharedpref();
    postStream = await DatabaseMethods().getPosts();
    setState(() {});
  }

  @override
  void initState() {
    getontheload();
    super.initState();
  }

  Widget allPosts() {
    return StreamBuilder(
      stream: postStream,
      builder: (context, AsyncSnapshot snapshot) {
        return snapshot.hasData
            ? ListView.builder(
                padding: EdgeInsets.only(bottom: 20.0),
                itemCount: snapshot.data.docs.length,
                itemBuilder: (context, index) {
                  DocumentSnapshot ds = snapshot.data.docs[index];
                  return Container(
                    margin: EdgeInsets.only(
                      left: 30.0,
                      right: 30.0,
                      bottom: 20.0,
                    ),
                    child: Material(
                      elevation: 3.0,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 15.0,
                                left: 10.0,
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(30),
                                    child:
                                        ds["UserImage"] != null &&
                                            ds["UserImage"].isNotEmpty
                                        ? ds["UserImage"].startsWith('http')
                                              ? Image.network(
                                                  ds["UserImage"],
                                                  height: 40,
                                                  width: 40,
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) {
                                                        return Container(
                                                          height: 40,
                                                          width: 40,
                                                          color:
                                                              Colors.grey[300],
                                                          child: Icon(
                                                            Icons.person,
                                                          ),
                                                        );
                                                      },
                                                )
                                              : Image.file(
                                                  File(ds["UserImage"]),
                                                  height: 40,
                                                  width: 40,
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) {
                                                        return Container(
                                                          height: 40,
                                                          width: 40,
                                                          color:
                                                              Colors.grey[300],
                                                          child: Icon(
                                                            Icons.person,
                                                          ),
                                                        );
                                                      },
                                                )
                                        : Container(
                                            height: 40,
                                            width: 40,
                                            color: Colors.grey[300],
                                            child: Icon(Icons.person),
                                          ),
                                  ),
                                  SizedBox(width: 15.0),
                                  Text(
                                    ds['UserName'] ?? "Anonymous",
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 18.0,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 15.0),
                            ds['Image'] != null && ds['Image'].isNotEmpty
                                ? ds['Image'].startsWith('http')
                                      ? Image.network(
                                          ds['Image'],
                                          height: 190,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          loadingBuilder:
                                              (
                                                context,
                                                child,
                                                loadingProgress,
                                              ) {
                                                if (loadingProgress == null)
                                                  return child;
                                                return Container(
                                                  height: 190,
                                                  child: Center(
                                                    child:
                                                        CircularProgressIndicator(),
                                                  ),
                                                );
                                              },
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return Container(
                                                  height: 190,
                                                  color: Colors.grey[300],
                                                  child: Center(
                                                    child: Icon(
                                                      Icons.image_not_supported,
                                                      size: 50,
                                                    ),
                                                  ),
                                                );
                                              },
                                        )
                                      : Image.file(
                                          File(ds['Image']),
                                          height: 190,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return Container(
                                                  height: 190,
                                                  color: Colors.grey[300],
                                                  child: Center(
                                                    child: Icon(
                                                      Icons.image_not_supported,
                                                      size: 50,
                                                    ),
                                                  ),
                                                );
                                              },
                                        )
                                : Container(
                                    height: 190,
                                    color: Colors.grey[300],
                                    child: Center(
                                      child: Icon(
                                        Icons.image_not_supported,
                                        size: 50,
                                      ),
                                    ),
                                  ),
                            SizedBox(height: 8.0),
                            Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: Colors.blue,
                                    size: 20,
                                  ),
                                  SizedBox(width: 5.0),
                                  Expanded(
                                    child: Text(
                                      "${ds['PlaceName'] ?? 'Unknown'}, ${ds['CityName'] ?? 'Unknown'}",
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 18.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 8.0),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 10.0,
                                right: 10.0,
                              ),
                              child: Text(
                                ds["Caption"] ?? "No caption",
                                style: TextStyle(
                                  color: Color.fromARGB(179, 0, 0, 0),
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(height: 10.0),
                            Padding(
                              padding: const EdgeInsets.only(left: 20.0),
                              child: Row(
                                children: [
                                  GestureDetector(
                                    onTap: () async {
                                      if (ds["Like"].contains(id)) {
                                        // Unlike
                                        await FirebaseFirestore.instance
                                            .collection("Posts")
                                            .doc(ds.id)
                                            .update({
                                              "Like": FieldValue.arrayRemove([
                                                id,
                                              ]),
                                            });
                                      } else {
                                        // Like
                                        await DatabaseMethods().addLike(
                                          ds.id,
                                          id!,
                                        );
                                      }
                                      setState(() {});
                                    },
                                    child: Icon(
                                      ds["Like"].contains(id)
                                          ? Icons.favorite
                                          : Icons.favorite_outline,
                                      color: ds["Like"].contains(id)
                                          ? Colors.red
                                          : Colors.black54,
                                    ),
                                  ),
                                  SizedBox(width: 8.0),
                                  Text(
                                    "Like",
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(width: 25.0),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => CommentPage(
                                            userimage: image!,
                                            username: name!,
                                            postid: ds.id,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Icon(
                                      Icons.comment_outlined,
                                      color: Colors.black54,
                                      size: 24.0,
                                    ),
                                  ),
                                  SizedBox(width: 8.0),
                                  Text(
                                    "Comment",
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 15.0),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              )
            : Center(child: CircularProgressIndicator());
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: AppDrawer(name: name, onClose: () => Navigator.pop(context)),
      body: Container(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image.asset(
                  "images/home.png",
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height / 2.5,
                  fit: BoxFit.cover,
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    top: 50.0,
                    left: 20.0,
                    right: 20.0,
                  ),
                  child: Row(
                    children: [
                      Material(
                        elevation: 3.0,
                        borderRadius: BorderRadius.circular(10),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => TopPlaces(),
                              ),
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Image.asset(
                              "images/pin.png",
                              height: 35,
                              width: 35,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      Spacer(),
                      Material(
                        elevation: 3.0,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddPage(),
                                ),
                              );
                            },
                            child: Icon(
                              Icons.add,
                              color: Colors.blue,
                              size: 30.0,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.0),
                      Material(
                        elevation: 3.0,
                        borderRadius: BorderRadius.circular(60),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(60),
                          child: GestureDetector(
                            onTap: () {
                              _scaffoldKey.currentState?.openDrawer();
                            },
                            child: Image.asset(
                              "images/boy.jpg",
                              height: 45,
                              width: 45,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 160.0, left: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Travelers",
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Lato',
                          fontSize: 55.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        "Explore the world",
                        style: TextStyle(
                          color: Color.fromARGB(205, 255, 255, 255),
                          fontSize: 20.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(
                    left: 30.0,
                    right: 30.0,
                    top: MediaQuery.of(context).size.height / 2.7,
                  ),
                  child: Material(
                    elevation: 5.0,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.only(left: 20.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(width: 1.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: TextField(
                        cursorColor: Colors.black,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "Search Your Destination",
                          suffixIcon: Icon(Icons.search),
                          contentPadding: EdgeInsets.symmetric(vertical: 12.0),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.0),
            Expanded(child: allPosts()),
          ],
        ),
      ),
    );
  }
}
