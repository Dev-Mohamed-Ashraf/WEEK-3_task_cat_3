import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String?> signUpUser({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      final user = userCredential.user!;
      final uid = user.uid;

      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await user.sendEmailVerification();

      await _auth.signOut();

      return "email_not_verified";
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        return "كلمة المرور ضعيفة جداً";
      } else if (e.code == 'email-already-in-use') {
        return "البريد الإلكتروني مسجل مسبقاً";
      }
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user!;

      if (!user.emailVerified) {
        await _auth.signOut();
        return "email_not_verified";
      }

      return "success";
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return "لا يوجد حساب بهذا البريد الإلكتروني";
      } else if (e.code == 'wrong-password') {
        return "كلمة المرور غير صحيحة";
      }
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> resendVerificationEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await credential.user!.sendEmailVerification();
      await _auth.signOut();
      return "success";
    } catch (e) {
      return e.toString();
    }
  }

  Future<Map<String, dynamic>?> fetchUserData() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot doc = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();
        return doc.data() as Map<String, dynamic>?;
      }
    } catch (_) {}
    return null;
  }

  Future<String?> resetPassword({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return "success";
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return "لا يوجد حساب مرتبط بهذا البريد الإلكتروني";
      }
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return "canceled";

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential =
          await _auth.signInWithCredential(credential);
      User? user = userCredential.user;

      if (user != null) {
        DocumentSnapshot userDoc =
            await _firestore.collection('users').doc(user.uid).get();

        if (!userDoc.exists) {
          await _firestore.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'name': user.displayName ?? "No Name",
            'email': user.email,
            'phone': user.phoneNumber ?? "No Phone",
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      return "success";
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> logOut() async {
    await _auth.signOut();
    await GoogleSignIn().signOut();
  }
}
