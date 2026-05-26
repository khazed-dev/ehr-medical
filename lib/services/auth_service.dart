import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';
import 'encryption_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseService _firebaseService = FirebaseService();
  final EncryptionService _encryptionService = EncryptionService();

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Get current user stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Register with email and password
  Future<UserModel> register({
    required String email,
    required String password,
    required String role, // 'patient' or 'doctor'
    required String fullName,
    String? phoneNumber,
    String? address,
    String? cccd,
    String? specialty, // For doctors
    String? licenseNumber, // For doctors (hospital name)
  }) async {
    try {
      // 1. Create Firebase Auth user
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final userId = userCredential.user!.uid;

      // 2. Generate RSA keypair
      final keyPair = _encryptionService.generateRSAKeyPair();
      final publicKeyPEM = _encryptionService.publicKeyToPEM(keyPair.publicKey);
      final privateKeyPEM = _encryptionService.privateKeyToPEM(keyPair.privateKey);

      // 3. Create DID on blockchain via Cloud Function
      final didResult = await _firebaseService.createDID(publicKeyPEM, role);
      final did = didResult['did'] as String;

      // 4. Create user model
      final user = UserModel(
        id: userId,
        email: email,
        role: role,
        displayName: fullName,
        did: did,
        publicKey: publicKeyPEM,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isActive: true,
        phoneNumber: phoneNumber,
        address: address,
        cccd: cccd,
        hospitalName: licenseNumber, // Using hospitalName field
        specialization: specialty,
      );

      // 5. Save user to Firestore
      await _firebaseService.saveUser(userId, user);

      // 6. Store private key locally (encrypted with device security)
      // TODO: Implement secure local storage for private key
      // For now, log it (in production, use flutter_secure_storage)
      print('⚠️ Private Key (store securely): $privateKeyPEM');

      return user;
    } catch (e) {
      // Cleanup if registration fails
      try {
        if (_auth.currentUser != null) {
          await _auth.currentUser!.delete();
        }
      } catch (_) {
        // Ignore cleanup errors
      }
      throw Exception('Registration failed: $e');
    }
  }

  /// Login with email and password
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      // 1. Sign in with Firebase Auth
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final userId = userCredential.user!.uid;

      // 2. Get user data from Firestore
      final user = await _firebaseService.getUser(userId);
      
      if (user == null) {
        await logout();
        throw Exception('User data not found in database');
      }

      if (!user.isActive) {
        await logout();
        throw Exception('Account is deactivated. Please contact support.');
      }

      // Update last login time
      await _firebaseService.updateUser(userId, {
        'lastLoginAt': DateTime.now().toIso8601String(),
      });

      return user;
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No user found with this email';
          break;
        case 'wrong-password':
          errorMessage = 'Incorrect password';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address';
          break;
        case 'user-disabled':
          errorMessage = 'This account has been disabled';
          break;
        case 'too-many-requests':
          errorMessage = 'Too many login attempts. Please try again later';
          break;
        default:
          errorMessage = 'Login failed: ${e.message}';
      }
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  /// Logout
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Logout failed: $e');
    }
  }

  /// Get current user data
  Future<UserModel?> getCurrentUserData() async {
    final user = currentUser;
    if (user == null) return null;

    return await _firebaseService.getUser(user.uid);
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No user found with this email';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address';
          break;
        default:
          errorMessage = 'Failed to send reset email: ${e.message}';
      }
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('Failed to send reset email: $e');
    }
  }

  /// Update profile
  Future<void> updateProfile(Map<String, dynamic> data) async {
    final user = currentUser;
    if (user == null) throw Exception('No user logged in');

    try {
      data['updatedAt'] = DateTime.now().toIso8601String();
      await _firebaseService.updateUser(user.uid, data);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  /// Update email
  Future<void> updateEmail(String newEmail) async {
    final user = currentUser;
    if (user == null) throw Exception('No user logged in');

    try {
      await user.updateEmail(newEmail);
      await _firebaseService.updateUser(user.uid, {
        'email': newEmail,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'requires-recent-login':
          errorMessage = 'Please re-authenticate to update email';
          break;
        case 'email-already-in-use':
          errorMessage = 'This email is already in use';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address';
          break;
        default:
          errorMessage = 'Failed to update email: ${e.message}';
      }
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('Failed to update email: $e');
    }
  }

  /// Update password
  Future<void> updatePassword(String newPassword) async {
    final user = currentUser;
    if (user == null) throw Exception('No user logged in');

    try {
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'requires-recent-login':
          errorMessage = 'Please re-authenticate to update password';
          break;
        case 'weak-password':
          errorMessage = 'Password is too weak';
          break;
        default:
          errorMessage = 'Failed to update password: ${e.message}';
      }
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('Failed to update password: $e');
    }
  }

  /// Check if email exists
  Future<bool> emailExists(String email) async {
    try {
      final methods = await _auth.fetchSignInMethodsForEmail(email);
      return methods.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Re-authenticate user (required for sensitive operations)
  Future<void> reauthenticate(String password) async {
    final user = currentUser;
    if (user == null) throw Exception('No user logged in');
    if (user.email == null) throw Exception('User email not found');

    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'wrong-password':
          errorMessage = 'Incorrect password';
          break;
        case 'user-mismatch':
          errorMessage = 'Credential does not match current user';
          break;
        default:
          errorMessage = 'Re-authentication failed: ${e.message}';
      }
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('Re-authentication failed: $e');
    }
  }

  /// Delete account
  Future<void> deleteAccount() async {
    final user = currentUser;
    if (user == null) throw Exception('No user logged in');

    try {
      // Delete user data from Firestore
      await _firebaseService.updateUser(user.uid, {
        'isActive': false,
        'deletedAt': DateTime.now().toIso8601String(),
      });

      // Delete auth account
      await user.delete();
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'requires-recent-login':
          errorMessage = 'Please re-authenticate to delete account';
          break;
        default:
          errorMessage = 'Failed to delete account: ${e.message}';
      }
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('Failed to delete account: $e');
    }
  }

  /// Check if user is authenticated
  bool isAuthenticated() {
    return currentUser != null;
  }

  /// Get user role
  Future<String?> getUserRole() async {
    final userData = await getCurrentUserData();
    return userData?.role;
  }
}
