import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<User?> signup(String email, String password )async{
    try{
      final UserCredential result = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      return result.user;
    }
    on FirebaseAuthException catch(e){
      Get.snackbar("SignUp Failed","Fix",snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<User?> login(String email, String password)async{
    try{
      final UserCredential result = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return result.user;
    }on FirebaseAuthException{
      Get.snackbar("Login Failed","Fix",snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<User?> logout()async{
    try{
      await _auth.signOut();
      Get.snackbar("Signed Out","Successfully",snackPosition: SnackPosition.BOTTOM);
    }catch(e){
      Get.snackbar("Error","Fix",snackPosition: SnackPosition.BOTTOM);
    }
  }
}