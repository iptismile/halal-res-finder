import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/user_entity.dart';

abstract class AuthRemoteDataSource {
  Future<UserEntity> signInWithEmail(String email, String password);
  Future<UserEntity> signInWithGoogle();
  Future<UserEntity> signUpWithEmail(
      String email, String password, String displayName);
  Future<void> signOut();
  Stream<UserEntity?> get authStateChanges;
  UserEntity? get currentUser;
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  AuthRemoteDataSourceImpl(this._auth, this._googleSignIn);

  @override
  Future<UserEntity> signInWithEmail(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
        email: email, password: password);
    return _toEntity(cred.user!);
  }

  @override
  Future<UserEntity> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) throw Exception('Google sign in cancelled');
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final cred = await _auth.signInWithCredential(credential);
    await _saveUserToFirestore(cred.user!);
    return _toEntity(cred.user!);
  }

  @override
  Future<UserEntity> signUpWithEmail(
      String email, String password, String displayName) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    await cred.user!.updateDisplayName(displayName);
    await _saveUserToFirestore(cred.user!, displayName: displayName);
    return _toEntity(cred.user!, displayName: displayName);
  }

  @override
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  @override
  Stream<UserEntity?> get authStateChanges =>
      _auth.authStateChanges().map((user) => user != null ? _toEntity(user) : null);

  @override
  UserEntity? get currentUser =>
      _auth.currentUser != null ? _toEntity(_auth.currentUser!) : null;

  UserEntity _toEntity(User user, {String? displayName}) => UserEntity(
        id: user.uid,
        email: user.email ?? '',
        displayName: displayName ?? user.displayName ?? 'User',
        photoUrl: user.photoURL,
        createdAt: user.metadata.creationTime ?? DateTime.now(),
      );

  Future<void> _saveUserToFirestore(User user, {String? displayName}) async {
    final firestore = FirebaseFirestore.instance;
    await firestore
        .collection(AppConstants.usersCollection)
        .doc(user.uid)
        .set({
      'email': user.email,
      'displayName': displayName ?? user.displayName ?? 'User',
      'photoUrl': user.photoURL,
      'createdAt': FieldValue.serverTimestamp(),
      'role': 'user',
    }, SetOptions(merge: true));
  }
}
