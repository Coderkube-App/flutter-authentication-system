import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_firebase_auth/routes/app_pages.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:get/get.dart';
import 'firestore_service.dart';
import '../utils/auth_utils.dart' hide generateNonce;

class AuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final FirestoreService _firestoreService = Get.find<FirestoreService>();

  final Rx<User?> _user = Rx<User?>(null);
  User? get user => _user.value;

  @override
  void onInit() {
    super.onInit();
    _user.bindStream(_auth.authStateChanges());
    _googleSignIn.initialize();
  }

  @override
  void onReady() {
    super.onReady();
    // Use 'ever' to listen to changes and navigate automatically
    // The first time it runs, it will handle the initial state
    ever(_user, _initialScreen);
  }

  _initialScreen(User? user) {
    if (user == null) {
      Get.offAllNamed(Routes.LOGIN);
    } else {
      Get.offAllNamed(Routes.HOME);
    }
  }

  Future<UserCredential?> registerWithEmail(String email, String password, String firstName, String lastName) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (credential.user != null) {
        await _firestoreService.saveUserData(
          uid: credential.user!.uid,
          email: email,
          firstName: firstName,
          lastName: lastName,
        );
      }
      return credential;
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Error', e.message ?? 'Registration failed');
      return null;
    }
  }

  Future<UserCredential?> loginWithEmail(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Error', e.message ?? 'Login failed');
      return null;
    }
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.authenticate();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: null,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await _auth.signInWithCredential(credential);
      
      if (userCredential.additionalUserInfo?.isNewUser ?? false) {
        // For social logins, we might not have first/last name separately, 
        // but we can try to split the display name
        String fullName = userCredential.user?.displayName ?? '';
        List<String> names = fullName.split(' ');
        String firstName = names.isNotEmpty ? names.first : 'User';
        String lastName = names.length > 1 ? names.last : '';
        
        await _firestoreService.saveUserData(
          uid: userCredential.user!.uid,
          email: userCredential.user!.email ?? '',
          firstName: firstName,
          lastName: lastName,
        );
      }
      
      return userCredential;
    } catch (e) {
      Get.snackbar('Error', 'Google sign in failed');
      return null;
    }
  }

  Future<UserCredential?> signInWithApple() async {
    try {
      final rawNonce = generateNonce();
      final nonce = sha256ofString(rawNonce);

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      final OAuthProvider oAuthProvider = OAuthProvider('apple.com');
      final AuthCredential credential = oAuthProvider.credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
        rawNonce: rawNonce,
      );

      UserCredential userCredential = await _auth.signInWithCredential(credential);

      if (userCredential.additionalUserInfo?.isNewUser ?? false) {
        await _firestoreService.saveUserData(
          uid: userCredential.user!.uid,
          email: appleCredential.email ?? userCredential.user!.email ?? '',
          firstName: appleCredential.givenName ?? 'User',
          lastName: appleCredential.familyName ?? '',
        );
      }

      return userCredential;
    } catch (e) {
      Get.snackbar('Error', 'Apple sign in failed');
      return null;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }
}
