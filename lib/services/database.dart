// ignore_for_file: await_only_futures
import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseMethods {
  Future addUserDetails(Map<String, dynamic> userInfoMap, String id) async {
    return await FirebaseFirestore.instance
        .collection("users")
        .doc(id)
        .set(userInfoMap);
  }

  Future<QuerySnapshot> getUserbyEmail(String email) async {
    return await FirebaseFirestore.instance
        .collection("users")
        .where("Email", isEqualTo: email)
        .get();
  }

  Future addPost(Map<String, dynamic> userInfoMap, String id) async {
    return await FirebaseFirestore.instance
        .collection("Posts")
        .doc(id)
        .set(userInfoMap);
  }

  Future<Stream<QuerySnapshot>> getPosts() async {
    return await FirebaseFirestore.instance.collection("Posts").snapshots();
  }

  Future addLike(String id, String userid) async {
    return await FirebaseFirestore.instance.collection("Posts").doc(id).update({
      "Like": FieldValue.arrayUnion([userid]),
    });
  }

  Future addComment(Map<String, dynamic> userInfoMap, String id) async {
    return await FirebaseFirestore.instance
        .collection("Posts")
        .doc(id)
        .collection("Comment")
        .add(userInfoMap);
  }

  Stream getComments(String postId) {
    return FirebaseFirestore.instance
        .collection('Posts')
        .doc(postId)
        .collection('Comment')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  Future<void> deleteComment(String postId, String commentId) async {
    await FirebaseFirestore.instance
        .collection('Posts')
        .doc(postId)
        .collection('Comment')
        .doc(commentId)
        .delete();
  }
}
