import 'package:flutter/material.dart';
import 'package:travals_app/services/database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CommentPage extends StatefulWidget {
  final String username, userimage, postid;
  CommentPage({
    required this.userimage,
    required this.username,
    required this.postid,
  });

  @override
  State<CommentPage> createState() => _CommentPageState();
}

class _CommentPageState extends State<CommentPage> {
  TextEditingController commentcontroller = TextEditingController();
  Set<String> selectedComments = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 20.0, left: 20.0),
                child: SizedBox(
                  height: 50,
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Material(
                          elevation: 3.0,
                          borderRadius: BorderRadius.circular(30),
                          child: Container(
                            padding: EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Icon(
                              Icons.arrow_back_ios_new_outlined,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: MediaQuery.of(context).size.width / 8),
                      Text(
                        "Add Comment",
                        style: TextStyle(
                          color: Colors.blue,
                          fontSize: 26.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Padding(padding: const EdgeInsets.only(left: 50.0)),
                      AnimatedSwitcher(
                        duration: Duration(milliseconds: 200),
                        child: selectedComments.isNotEmpty
                            ? Row(
                                key: ValueKey('delete'),
                                children: [
                                  Text(
                                    '${selectedComments.length}',
                                    style: TextStyle(
                                      color: Colors.blue,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                      size: 25,
                                    ),
                                    tooltip: "Delete selected",
                                    onPressed: () async {
                                      for (var commentId in selectedComments) {
                                        await DatabaseMethods().deleteComment(
                                          widget.postid,
                                          commentId,
                                        );
                                      }
                                      setState(() {
                                        selectedComments.clear();
                                      });
                                    },
                                  ),
                                ],
                              )
                            : SizedBox(width: 48),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10.0),
              Expanded(
                child: Material(
                  elevation: 3.0,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                  child: Container(
                    padding: EdgeInsets.only(
                      left: 20.0,
                      right: 20.0,
                      top: 10.0,
                    ),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(186, 250, 247, 247),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    width: MediaQuery.of(context).size.width,
                    child: StreamBuilder(
                      stream: DatabaseMethods().getComments(widget.postid),
                      builder: (context, AsyncSnapshot snapshot) {
                        if (!snapshot.hasData) {
                          return Center(child: CircularProgressIndicator());
                        }
                        if (snapshot.data.docs.isEmpty) {
                          return Center(child: Text("No comments yet."));
                        }
                        return ListView.builder(
                          itemCount: snapshot.data.docs.length,
                          itemBuilder: (context, index) {
                            var comment = snapshot.data.docs[index];
                            String commentId = comment.id;
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4.0,
                              ),
                              child: Material(
                                elevation: 2.0,
                                borderRadius: BorderRadius.circular(10),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundImage:
                                        comment["UserImage"] != null &&
                                            comment["UserImage"].isNotEmpty
                                        ? NetworkImage(comment["UserImage"])
                                        : null,
                                    child:
                                        comment["UserImage"] == null ||
                                            comment["UserImage"].isEmpty
                                        ? Icon(Icons.person)
                                        : null,
                                  ),
                                  title: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          comment["UserName"] ?? "Anonymous",
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                      Checkbox(
                                        value: selectedComments.contains(
                                          commentId,
                                        ),
                                        onChanged: (bool? value) {
                                          setState(() {
                                            if (value == true) {
                                              selectedComments.add(commentId);
                                            } else {
                                              selectedComments.remove(
                                                commentId,
                                              );
                                            }
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                  subtitle: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          comment["Comment"] ?? "",
                                          style: TextStyle(
                                            fontSize: 17.5,
                                            fontWeight: FontWeight.w400,
                                           
                                          ),
                                          maxLines: null,
                                        ),
                                      ),
                                      SizedBox(width: 15),
                                      if (comment["timestamp"] != null)
                                        Text(
                                          "${(comment["timestamp"] as Timestamp).toDate().day}/"
                                          "${(comment["timestamp"] as Timestamp).toDate().month}/"
                                          "${(comment["timestamp"] as Timestamp).toDate().year}",
                                          style: TextStyle(
                                            fontSize: 12.0,
                                            color: Colors.black,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.only(
                  left: 20.0,
                  right: 20.0,
                  top: 10.0,
                  bottom: 20.0,
                ),
                color: Colors.white,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.only(left: 10.0),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.black45, width: 2.0),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: TextField(
                          controller: commentcontroller,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: " Write a Comment....",
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.0),
                    GestureDetector(
                      onTap: () async {
                        Map<String, dynamic> addComment = {
                          "UserName": widget.username,
                          "UserImage": widget.userimage,
                          "Comment": commentcontroller.text,
                          "timestamp": FieldValue.serverTimestamp(),
                        };
                        await DatabaseMethods().addComment(
                          addComment,
                          widget.postid,
                        );
                        commentcontroller.text = "";
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.send,
                          color: Colors.white,
                          size: 30.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
