import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  static final _auth = FirebaseAuth.instance;
  static final _db   = FirebaseFirestore.instance;

  static User? get currentUser => _auth.currentUser;

  // ── Patient sign up ───────────────────────────────
  static Future<String?> signUpPatient({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String bloodGroup,
  }) async {
    try {
      debugPrint('=== PATIENT SIGNUP: $email ===');
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      debugPrint('=== AUTH SUCCESS: ${cred.user!.uid} ===');

      await _db.collection('users').doc(cred.user!.uid).set({
        'uid':         cred.user!.uid,
        'name':        name,
        'email':       email.trim(),
        'phone':       phone,
        'bloodGroup':  bloodGroup,
        'role':        'Patient',
        'pulsePoints': 0,
        'createdAt':   FieldValue.serverTimestamp(),
      });

      debugPrint('=== FIRESTORE SAVE SUCCESS ===');
      return null;

    } on FirebaseAuthException catch (e) {
      debugPrint('=== SIGNUP AUTH ERROR: ${e.code} | ${e.message} ===');
      return _errorMessage(e.code);
    } catch (e) {
      debugPrint('=== SIGNUP GENERAL ERROR: $e ===');
      return 'Something went wrong: $e';
    }
  }

  // ── Driver sign up ────────────────────────────────
  static Future<Map<String, dynamic>> signUpDriver({
    required String password,
    required String name,
    required String phone,
    required String email,
    required String address,
    required String vehicleType,
    required String vehicleNumber,
  }) async {
    try {
      final prefix   = vehicleType == 'Ambulance' ? 'AMB' : 'CAB';
      final driverId =
          '$prefix-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
      final fakeEmail =
      '$driverId@pulseone.driver'.toLowerCase();

      debugPrint('=== DRIVER SIGNUP: $driverId ===');

      final cred = await _auth.createUserWithEmailAndPassword(
        email: fakeEmail,
        password: password,
      );
      await _db.collection('drivers').doc(cred.user!.uid).set({
        'uid':           cred.user!.uid,
        'driverId':      driverId,
        'name':          name,
        'phone':         phone,
        'email':         email,
        'address':       address,
        'vehicleType':   vehicleType,
        'vehicleNumber': vehicleNumber,
        'isAmbulance':   vehicleType == 'Ambulance',
        'isOnline':      false,
        'role':          'Driver/Cab',
        'createdAt':     FieldValue.serverTimestamp(),
      });

      debugPrint('=== DRIVER SIGNUP SUCCESS: $driverId ===');
      return {'error': null, 'driverId': driverId};

    } on FirebaseAuthException catch (e) {
      debugPrint('=== DRIVER SIGNUP ERROR: ${e.code} ===');
      return {'error': _errorMessage(e.code), 'driverId': null};
    } catch (e) {
      debugPrint('=== DRIVER SIGNUP GENERAL ERROR: $e ===');
      return {'error': 'Something went wrong: $e', 'driverId': null};
    }
  }

  // ── Hospital sign up ──────────────────────────────
  static Future<Map<String, dynamic>> signUpHospital({
    required String password,
    required String hospitalName,
    required String phone,
    required String email,
    required String address,
  }) async {
    try {
      final hospitalId =
          'HOSP-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
      final fakeEmail =
      '$hospitalId@pulseone.hospital'.toLowerCase();

      debugPrint('=== HOSPITAL SIGNUP: $hospitalId ===');

      final cred = await _auth.createUserWithEmailAndPassword(
        email: fakeEmail,
        password: password,
      );
      await _db.collection('hospitals').doc(cred.user!.uid).set({
        'uid':         cred.user!.uid,
        'hospitalId':  hospitalId,
        'name':        hospitalName,
        'phone':       phone,
        'email':       email,
        'address':     address,
        'role':        'Hospital',
        'isAccepting': true,
        'generalBeds': 50,
        'icuBeds':     15,
        'opdSlots':    10,
        'createdAt':   FieldValue.serverTimestamp(),
      });

      debugPrint('=== HOSPITAL SIGNUP SUCCESS: $hospitalId ===');
      return {'error': null, 'hospitalId': hospitalId};

    } on FirebaseAuthException catch (e) {
      debugPrint('=== HOSPITAL SIGNUP ERROR: ${e.code} ===');
      return {'error': _errorMessage(e.code), 'hospitalId': null};
    } catch (e) {
      debugPrint('=== HOSPITAL SIGNUP GENERAL ERROR: $e ===');
      return {'error': 'Something went wrong: $e', 'hospitalId': null};
    }
  }

  // ── Patient login — reads by UID, NOT by query ────
  static Future<Map<String, dynamic>> loginPatient({
    required String email,
    required String password,
  }) async {
    try {
      debugPrint('=== PATIENT LOGIN: $email ===');

      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      debugPrint('=== AUTH SUCCESS: ${cred.user!.uid} ===');

      // Read directly by UID — works with secure rules
      final doc = await _db
          .collection('users')
          .doc(cred.user!.uid)
          .get();

      if (!doc.exists) {
        debugPrint('=== FIRESTORE DOC NOT FOUND ===');
        // Doc missing but auth succeeded — create it
        return {
          'error': null,
          'data': {
            'uid':   cred.user!.uid,
            'email': email.trim(),
            'name':  '',
            'phone': '',
            'role':  'Patient',
          },
        };
      }

      debugPrint('=== PATIENT LOGIN COMPLETE ===');
      return {'error': null, 'data': doc.data()};

    } on FirebaseAuthException catch (e) {
      debugPrint('=== PATIENT LOGIN ERROR: ${e.code} | ${e.message} ===');
      return {'error': _errorMessage(e.code)};
    } catch (e) {
      debugPrint('=== PATIENT LOGIN GENERAL ERROR: $e ===');
      return {'error': 'Something went wrong: $e'};
    }
  }

  // ── Driver login — reads by UID ───────────────────
  static Future<Map<String, dynamic>> loginDriver({
    required String driverId,
    required String password,
  }) async {
    try {
      debugPrint('=== DRIVER LOGIN: $driverId ===');

      final fakeEmail =
          '${driverId.toLowerCase()}@pulseone.driver';

      final cred = await _auth.signInWithEmailAndPassword(
        email: fakeEmail,
        password: password,
      );
      debugPrint('=== AUTH SUCCESS: ${cred.user!.uid} ===');

      // Read directly by UID
      final doc = await _db
          .collection('drivers')
          .doc(cred.user!.uid)
          .get();

      if (!doc.exists) {
        debugPrint('=== DRIVER DOC NOT FOUND ===');
        return {'error': 'Account not found. Please sign up first.'};
      }

      debugPrint('=== DRIVER LOGIN COMPLETE ===');
      return {'error': null, 'data': doc.data()};

    } on FirebaseAuthException catch (e) {
      debugPrint('=== DRIVER LOGIN ERROR: ${e.code} | ${e.message} ===');
      return {'error': _errorMessage(e.code)};
    } catch (e) {
      debugPrint('=== DRIVER LOGIN GENERAL ERROR: $e ===');
      return {'error': 'Something went wrong: $e'};
    }
  }

  // ── Hospital login — reads by UID ─────────────────
  static Future<Map<String, dynamic>> loginHospital({
    required String hospitalId,
    required String password,
  }) async {
    try {
      debugPrint('=== HOSPITAL LOGIN: $hospitalId ===');

      final fakeEmail =
          '${hospitalId.toLowerCase()}@pulseone.hospital';

      final cred = await _auth.signInWithEmailAndPassword(
        email: fakeEmail,
        password: password,
      );
      debugPrint('=== AUTH SUCCESS: ${cred.user!.uid} ===');

      // Read directly by UID
      final doc = await _db
          .collection('hospitals')
          .doc(cred.user!.uid)
          .get();

      if (!doc.exists) {
        debugPrint('=== HOSPITAL DOC NOT FOUND ===');
        return {'error': 'Account not found. Please sign up first.'};
      }

      debugPrint('=== HOSPITAL LOGIN COMPLETE ===');
      return {'error': null, 'data': doc.data()};

    } on FirebaseAuthException catch (e) {
      debugPrint('=== HOSPITAL LOGIN ERROR: ${e.code} | ${e.message} ===');
      return {'error': _errorMessage(e.code)};
    } catch (e) {
      debugPrint('=== HOSPITAL LOGIN GENERAL ERROR: $e ===');
      return {'error': 'Something went wrong: $e'};
    }
  }

  // ── Sign out ──────────────────────────────────────
  static Future<void> signOut() async {
    await _auth.signOut();
    debugPrint('=== SIGNED OUT ===');
  }

  // ── Add pulse points ──────────────────────────────
  static Future<void> addPulsePoints(int points) async {
    final uid = currentUser?.uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).update({
      'pulsePoints': FieldValue.increment(points),
    });
  }

  // ── Save booking to Firestore ─────────────────────
  static Future<void> saveBooking({
    required String bookingId,
    required String serviceType,
    required String serviceName,
    required String serviceDetail,
    required int    amountPaid,
    required String paymentId,
    required String patientName,
    required String patientPhone,
    String? slotDate,
    String? slotTime,
    int earnedPoints = 10,
  }) async {
    final uid = currentUser?.uid ?? 'anonymous';

    // 1. Save the booking
    await _db.collection('bookings').add({
      'bookingId':     bookingId,
      'userId':        uid,
      'serviceType':   serviceType,
      'serviceName':   serviceName,
      'serviceDetail': serviceDetail,
      'amountPaid':    amountPaid,
      'paymentId':     paymentId,
      'patientName':   patientName,
      'patientPhone':  patientPhone,
      'slotDate':      slotDate,
      'slotTime':      slotTime,
      'status':        'Confirmed',
      'createdAt':     FieldValue.serverTimestamp(),
    });
    debugPrint('=== BOOKING SAVED: $bookingId ===');

    // 2. Award Pulse Points! (Only if they are logged in)
    if (uid != 'anonymous') {
      await addPulsePoints(earnedPoints);
      debugPrint('=== AWARDED $earnedPoints PULSE POINTS ===');
    }
  }

  // ── Error messages ────────────────────────────────
  static String _errorMessage(String code) {
    switch (code) {
      case 'invalid-credential':
        return 'Wrong email or password. Try again.';
      case 'user-not-found':
        return 'Account not found. Please sign up first.';
      case 'wrong-password':
        return 'Wrong password. Try again.';
      case 'email-already-in-use':
        return 'Account already exists. Please login.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'operation-not-allowed':
        return 'Email sign-in not enabled in Firebase.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'configuration-not-found':
        return 'Firebase not configured correctly.';
      default:
        return 'Error ($code). Try again.';
    }
  }
}