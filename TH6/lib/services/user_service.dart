import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/user_model.dart';
import 'package:firebase_core/firebase_core.dart';

class UserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _dbRef = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: 'https://th6-usermanagement-default-rtdb.asia-southeast1.firebasedatabase.app',
  ).ref();

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  String getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Mật khẩu quá yếu (tối thiểu 6 ký tự).';
      case 'email-already-in-use':
        return 'Email này đã được đăng ký tài khoản.';
      case 'invalid-email':
        return 'Địa chỉ email không hợp lệ.';
      case 'user-not-found':
        return 'Không tìm thấy tài khoản với email này.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email hoặc mật khẩu không chính xác.';
      case 'user-disabled':
        return 'Tài khoản này đã bị vô hiệu hóa.';
      case 'requires-recent-login':
        return 'Vui lòng đăng nhập lại để thực hiện thao tác đổi mật khẩu.';
      default:
        return e.message ?? 'Đã xảy ra lỗi xác thực.';
    }
  }

  Future<bool> registerUser({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      final UserCredential res = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (res.user != null) {
        await res.user!.updateDisplayName(fullName.trim());
        final newUser = UserModel(
          id: res.user!.uid,
          fullName: fullName.trim(),
          email: email.trim(),
          phone: phone.trim(),
          role: 'User',
          status: 'Active',
          createdAt: DateTime.now().toIso8601String(),
        );
        await _dbRef.child('users/${res.user!.uid}').set(newUser.toMap());
        return true;
      }
      return false;
    } catch (e) {
      rethrow;
    }
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> changePassword(String newPassword) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Không tìm thấy phiên đăng nhập.');
    }
    await user.updatePassword(newPassword);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Stream<UserModel?> getUserStream(String uid) {
    return _dbRef.child('users/$uid').onValue.map((event) {
      if (event.snapshot.value == null) return null;
      return UserModel.fromSnapshot(event.snapshot);
    });
  }

  Stream<List<UserModel>> getAllUsersStream() {
    return _dbRef.child('users').onValue.map((event) {
      final List<UserModel> usersList = [];
      if (event.snapshot.value != null) {
        final dataMap = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
        dataMap.forEach((key, value) {
          final userSnapshot = event.snapshot.child(key.toString());
          usersList.add(UserModel.fromSnapshot(userSnapshot));
        });
      }
      return usersList;
    });
  }

  Future<void> updateUserProfile({
    required String uid,
    required String fullName,
    required String phone,
  }) async {
    await _dbRef.child('users/$uid').update({
      'fullName': fullName.trim(),
      'phone': phone.trim(),
    });
    if (_auth.currentUser?.uid == uid) {
      await _auth.currentUser!.updateDisplayName(fullName.trim());
    }
  }

  Future<void> updateUserRole(String uid, String newRole) async {
    await _dbRef.child('users/$uid').update({'role': newRole});
  }

  Future<void> updateUserStatus(String uid, String newStatus) async {
    await _dbRef.child('users/$uid').update({'status': newStatus});
  }

  Future<void> deleteUserProfile(String uid) async {
    await _dbRef.child('users/$uid').remove();
  }
}