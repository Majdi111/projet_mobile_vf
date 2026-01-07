import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ============================================
  // SIGN UP - Save to correct collection
  // ============================================
  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required String gender,
    required DateTime dateOfBirth,
    required String userType, // ⭐ "client" or "provider"
    GeoPoint? location,
    int? startingHour,
    int? closingHour,
    String? shopName,
  }) async {
    try {
      debugPrint('Starting sign up for: $email');
      
      // Step 1: Create user in Firebase Auth
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      debugPrint('User created in Firebase Auth: ${userCredential.user?.uid}');

      String uid = userCredential.user!.uid;

      // Step 2: Prepare user data
      Map<String, dynamic> userData = {
        'email': email,
        'full_name': fullName,
        'phone_number': phoneNumber,
        'gender': gender,
        'date_birth': Timestamp.fromDate(dateOfBirth),
        'location': location ?? const GeoPoint(0, 0),
        'profileImage': '',
        'createdAt': FieldValue.serverTimestamp(),
      };

      // Step 3: Add extra fields for providers
      if (userType == 'provider') {
        userData['bio'] = '';
        userData['rating'] = 0.0;
        userData['totalReviews'] = 0;
        userData['isAvailable'] = true;
        if (shopName != null && shopName.isNotEmpty) userData['shop_name'] = shopName;
        if (startingHour != null) userData['starting_hour'] = startingHour;
        if (closingHour != null) userData['closing_hour'] = closingHour;
      }

      // ⭐ Step 4: Save to the CORRECT collection based on userType
      String collection = userType == 'client' ? 'clients' : 'providers';
      debugPrint('Saving user data to collection: $collection');
      await _db.collection(collection).doc(uid).set(userData);
      debugPrint('User data saved successfully!');

      return {
        'success': true,
        'userType': userType,
        'uid': uid,
      };
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException: ${e.code} - ${e.message}');
      String errorMessage;
      switch (e.code) {
        case 'weak-password':
          errorMessage = 'Password is too weak. ';
          break;
        case 'email-already-in-use':
          errorMessage = 'An account already exists with this email. ';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address.';
          break;
        default:
          errorMessage = 'Auth Error: ${e.code} - ${e.message}';
      }
      return {'success': false, 'error': errorMessage};
    } catch (e) {
      debugPrint('Unexpected error during sign up: $e');
      return {'success': false, 'error': 'Error: $e'};
    }
  }
  // ============================================
  // SIGN IN - Fetch from correct collection ⭐
  // ============================================
  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
    required String userType, // ⭐ "client" or "provider"
  }) async {
    try {
      debugPrint('🔐 Firebase Auth: Signing in with $email');
      
      // Step 1: Sign in with Firebase Auth
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      String uid = userCredential.user!.uid;
      debugPrint('✅ Firebase Auth successful. UID: $uid');

      // ⭐ Step 2: Fetch from the CORRECT collection based on userType
      String collection = userType == 'client' ? 'clients' : 'providers';
      debugPrint('📂 Fetching user data from collection: $collection');
      
      DocumentSnapshot userDoc =
          await _db.collection(collection).doc(uid).get();

      // Step 3: Check if user exists in the selected collection
      if (!userDoc.exists) {
        debugPrint('❌ User not found in $collection collection');
        // User signed in but doesn't exist in this collection
        await _auth.signOut(); // Sign them out
        return {
          'success': false,
          'error':
              'No $userType account found with this email. Did you select the correct account type?',
        };
      }

      debugPrint('✅ User data found in $collection collection');
      Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;

      return {
        'success': true,
        'userType': userType,
        'userData': userData,
        'uid': uid,
      };
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ Firebase Auth Error: ${e.code} - ${e.message}');
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No user found with this email.';
          break;
        case 'wrong-password':
        case 'invalid-credential':
          errorMessage = 'Invalid password. Please try again.';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email format.';
          break;
        case 'user-disabled':
          errorMessage = 'This account has been disabled.';
          break;
        case 'too-many-requests':
          errorMessage = 'Too many attempts. Please try again later.';
          break;
        case 'network-request-failed':
          errorMessage = 'Network error. Please check your internet connection.';
          break;
        default:
          errorMessage = 'Auth error: ${e.code}';
      }
      return {'success': false, 'error': errorMessage};
    } on FirebaseException catch (e) {
      debugPrint('❌ Firebase Error: ${e.code} - ${e.message}');
      return {'success': false, 'error': 'Firebase error: ${e.message}'};
    } catch (e) {
      debugPrint('⚠️ Unexpected error during sign in: $e');
      return {'success': false, 'error': 'An error occurred. Please try again.'};
    }
  }

  // ============================================
  // SIGN OUT
  // ============================================
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ============================================
  // FORGOT PASSWORD - Send password reset email
  // ============================================
  Future<Map<String, dynamic>> resetPassword({
    required String email,
  }) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return {
        'success': true,
        'message': 'Password reset email sent! Please check your inbox.',
      };
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No account found with this email.';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email format.';
          break;
        default:
          errorMessage = 'Error: ${e.message}';
      }
      return {'success': false, 'error': errorMessage};
    } catch (e) {
      return {'success': false, 'error': 'Error: $e'};
    }
  }

  // ============================================
  // GET CURRENT USER
  // ============================================
  User? getCurrentUser() {
    return _auth.currentUser;
  }
}
