import 'package:cloud_firestore/cloud_firestore.dart'; // ← ADDED THIS IMPORT
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class OtpService {
  static final _auth = FirebaseAuth.instance;

  static String? _verificationId;
  static int?    _resendToken;

  // ── Send OTP ──────────────────────────────────────
  static Future<void> sendOtp({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
    required Function(PhoneAuthCredential credential) onAutoVerified,
  }) async {
    String cleaned = phoneNumber.trim().replaceAll(RegExp(r'[^0-9+]'), '');

    if (!cleaned.startsWith('+')) {
      if (cleaned.startsWith('0')) {
        cleaned = cleaned.substring(1);
      }
      cleaned = '+91$cleaned';
    }

    debugPrint('=== SENDING OTP TO: $cleaned ===');

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: cleaned,
        timeout: const Duration(seconds: 60),
        forceResendingToken: _resendToken,
        verificationCompleted: (PhoneAuthCredential credential) {
          debugPrint('=== OTP AUTO VERIFIED ===');
          onAutoVerified(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('=== OTP FAILED: ${e.code} | ${e.message} ===');
          switch (e.code) {
            case 'invalid-phone-number':
              onError('Invalid phone number. Enter a valid 10-digit number.');
              break;
            case 'too-many-requests':
              onError('Too many OTP requests. Try again after some time.');
              break;
            case 'quota-exceeded':
              onError('OTP quota exceeded. Try again later.');
              break;
            default:
              onError('OTP error (${e.code}). Try again.');
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('=== OTP SENT SUCCESSFULLY ===');
          _verificationId = verificationId;
          _resendToken    = resendToken;
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          debugPrint('=== OTP AUTO RETRIEVAL TIMEOUT ===');
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      debugPrint('=== OTP GENERAL ERROR: $e ===');
      onError('Something went wrong: $e');
    }
  }

  // ── Verify OTP & Create Account ───────────────────
  static Future<Map<String, dynamic>> verifyOtp({
    required String otp,
    String? verificationId,
    Map<String, dynamic>? userData, // ← ADDED THIS PARAMETER
  }) async {
    final vId = verificationId ?? _verificationId;

    if (vId == null) {
      return {'error': 'Session expired. Request OTP again.', 'user': null};
    }

    debugPrint('=== VERIFYING OTP: $otp ===');

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: vId,
        smsCode: otp.trim(),
      );

      final result = await _auth.signInWithCredential(credential);

      // If we passed userData from the signup screen, create the email account!
      if (userData != null && result.user != null) {
        final errorMsg = await _linkEmailAndSaveToDatabase(result.user!, userData);
        if (errorMsg != null) {
          return {'error': errorMsg, 'user': null};
        }
      }

      debugPrint('=== OTP VERIFY SUCCESS ===');
      return {'error': null, 'user': result.user};

    } on FirebaseAuthException catch (e) {
      debugPrint('=== OTP VERIFY ERROR: ${e.code} ===');
      if (e.code == 'invalid-verification-code') {
        return {'error': 'Wrong OTP. Check and try again.', 'user': null};
      }
      return {'error': 'Verification failed (${e.code}).', 'user': null};
    } catch (e) {
      return {'error': 'Something went wrong: $e', 'user': null};
    }
  }

  // ── Auto Sign In & Create Account ─────────────────
  static Future<Map<String, dynamic>> signInWithCredential(
      PhoneAuthCredential credential, {
        Map<String, dynamic>? userData, // ← ADDED THIS PARAMETER
      }) async {
    try {
      final result = await _auth.signInWithCredential(credential);

      if (userData != null && result.user != null) {
        final errorMsg = await _linkEmailAndSaveToDatabase(result.user!, userData);
        if (errorMsg != null) {
          return {'error': errorMsg, 'user': null};
        }
      }

      return {'error': null, 'user': result.user};
    } catch (e) {
      return {'error': 'Auto-verification failed: $e', 'user': null};
    }
  }

  // ── Private Helper: Link Email & Save to DB ───────
  static Future<String?> _linkEmailAndSaveToDatabase(
      User phoneUser, Map<String, dynamic> data) async {
    try {
      debugPrint('=== CONVERTING TO EMAIL ACCOUNT ===');

      // 1. Link the Email and Password to this verified phone session
      final emailCred = EmailAuthProvider.credential(
        email: data['email'],
        password: data['password'],
      );
      await phoneUser.linkWithCredential(emailCred);

      // 2. Save all the profile details to Firestore
      await FirebaseFirestore.instance.collection('users').doc(phoneUser.uid).set({
        'uid': phoneUser.uid,
        'name': data['name'],
        'email': data['email'],
        'phone': data['phone'],
        'bloodGroup': data['bloodGroup'] ?? 'O+',
        'role': data['role'] ?? 'Patient',
        'pulsePoints': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return null; // Success!

    } on FirebaseAuthException catch (e) {
      // If the email is already in use, delete the temporary phone user so they aren't trapped
      await phoneUser.delete();
      if (e.code == 'email-already-in-use' || e.code == 'credential-already-in-use') {
        return 'This email is already registered. Please login.';
      }
      return e.message ?? 'Failed to create account.';
    } catch (e) {
      await phoneUser.delete();
      return 'Database error: $e';
    }
  }
}