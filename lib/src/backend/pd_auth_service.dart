import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class PDAuthService {
  PDAuthService._();

  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFunctions _functions = FirebaseFunctions.instanceFor(
    region: 'asia-south1',
  );

  static User? get currentUser => _auth.currentUser;

  // === SMS OTP state (Firebase Phone Auth) ===

  static String? _smsVerificationId;
  static int? _smsForceResendingToken;
  static ConfirmationResult? _smsWebConfirmationResult;

  // === WhatsApp OTP (Twilio via Cloud Functions) ===

  static Future<void> sendOtp({
    required String phone,
  }) async {
    try {
      final result = await _functions
          .httpsCallable('sendOtpViaWhatsApp')
          .call({'phone': phone});

      final data = result.data as Map<String, dynamic>;

      if (data['success'] != true) {
        throw FirebaseAuthException(
          code: 'otp-send-failed',
          message: 'Failed to send OTP.',
        );
      }

      debugPrint('OTP sent via ${data['channel']}');
    } catch (error) {
      debugPrint('sendOtp error: $error');
      rethrow;
    }
  }

  static Future<void> verifyOtp({
    required String smsCode,
    required String phone,
  }) async {
    final String cleanCode = smsCode.trim();

    if (cleanCode.isEmpty) {
      throw FirebaseAuthException(
        code: 'empty-otp',
        message: 'Enter the OTP code.',
      );
    }

    try {
      final result = await _functions
          .httpsCallable('verifyOtpViaWhatsApp')
          .call({'phone': phone, 'code': cleanCode});

      final data = result.data as Map<String, dynamic>;

      if (data['success'] != true || data['token'] == null) {
        throw FirebaseAuthException(
          code: 'otp-verify-failed',
          message: 'OTP verification failed.',
        );
      }

      final String customToken = data['token'] as String;

      await _auth.signInWithCustomToken(customToken);
    } catch (error) {
      debugPrint('verifyOtp error: $error');
      rethrow;
    }
  }

  // === SMS OTP (Firebase Phone Auth) ===

  static String formatPhoneForFirebase(String phone) {
    String digits = phone.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.startsWith('00')) {
      digits = digits.substring(2);
    }

    if (digits.startsWith('92') && digits.length == 12) {
      return '+$digits';
    }

    if (digits.startsWith('0') && digits.length == 11) {
      return '+92${digits.substring(1)}';
    }

    if (digits.startsWith('3') && digits.length == 10) {
      return '+92$digits';
    }

    if (phone.trim().startsWith('+')) {
      return phone.trim();
    }

    return '+$digits';
  }

  static Future<void> sendSmsOtp({
    required String phone,
  }) async {
    final String formattedPhone = formatPhoneForFirebase(phone);

    _smsVerificationId = null;
    _smsWebConfirmationResult = null;

    try {
      if (kIsWeb) {
        _smsWebConfirmationResult = await _auth.signInWithPhoneNumber(
          formattedPhone,
        );

        return;
      }

      final Completer<void> completer = Completer<void>();

      await _auth.verifyPhoneNumber(
        phoneNumber: formattedPhone,
        timeout: const Duration(seconds: 60),
        forceResendingToken: _smsForceResendingToken,
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            await _auth.signInWithCredential(credential);
          } catch (error) {
            debugPrint('Auto verification sign-in error: $error');
          }
        },
        verificationFailed: (FirebaseAuthException error) {
          if (!completer.isCompleted) {
            completer.completeError(error);
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          _smsVerificationId = verificationId;
          _smsForceResendingToken = resendToken;

          if (!completer.isCompleted) {
            completer.complete();
          }
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _smsVerificationId = verificationId;
        },
      );

      return completer.future;
    } catch (error) {
      debugPrint('sendSmsOtp error: $error');
      rethrow;
    }
  }

  static Future<void> verifySmsOtp({
    required String smsCode,
  }) async {
    final String cleanCode = smsCode.trim();

    if (cleanCode.isEmpty) {
      throw FirebaseAuthException(
        code: 'empty-otp',
        message: 'Please enter the OTP code.',
      );
    }

    try {
      if (kIsWeb) {
        final ConfirmationResult? confirmationResult =
            _smsWebConfirmationResult;

        if (confirmationResult == null) {
          throw FirebaseAuthException(
            code: 'otp-not-sent',
            message: 'OTP session expired. Please resend OTP.',
          );
        }

        await confirmationResult.confirm(cleanCode);
        return;
      }

      final String? verificationId = _smsVerificationId;

      if (verificationId == null) {
        throw FirebaseAuthException(
          code: 'otp-not-sent',
          message: 'OTP session expired. Please resend OTP.',
        );
      }

      final PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: cleanCode,
      );

      await _auth.signInWithCredential(credential);
    } catch (error) {
      debugPrint('verifySmsOtp error: $error');
      rethrow;
    }
  }

  static Future<void> resendSmsOtp({
    required String phone,
  }) async {
    await sendSmsOtp(phone: phone);
  }

  // === Common ===

  static Future<void> signOut() async {
    await _auth.signOut();

    _smsVerificationId = null;
    _smsWebConfirmationResult = null;
    _smsForceResendingToken = null;
  }

  static String errorMessage(dynamic error) {
    if (error is FirebaseFunctionsException) {
      switch (error.code) {
        case 'functions/unauthenticated':
          return 'Authentication error. Try logging in again.';
        case 'functions/not-found':
          return 'Service unavailable. Try again later.';
        case 'functions/internal':
          return 'Function call failed. Check the emulator is running with "firebase emulators:start".';
        default:
          return error.message ?? 'WhatsApp OTP service error.';
      }
    }

    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-phone-number':
          return 'Phone number format is invalid. Use Pakistani format like 03330000001.';
        case 'invalid-verification-code':
          return 'OTP code is incorrect. Please try again.';
        case 'session-expired':
          return 'OTP session expired. Please resend OTP.';
        case 'quota-exceeded':
          return 'Firebase SMS quota exceeded. Use test phone numbers for development.';
        case 'too-many-requests':
          return 'Too many OTP attempts. Please wait and try again.';
        case 'captcha-check-failed':
          return 'reCAPTCHA failed. Refresh browser and try again.';
        case 'otp-not-sent':
          return error.message ?? 'OTP session expired. Please resend OTP.';
        case 'empty-otp':
          return error.message ?? 'Please enter OTP.';
        case 'otp-send-failed':
          return error.message ?? 'Failed to send OTP.';
        case 'otp-verify-failed':
          return error.message ?? 'OTP verification failed.';
        default:
          return error.message ?? 'Phone verification failed.';
      }
    }

    if (error is Exception) {
      final String text = error.toString();

      if (text.contains('otp-send-failed') ||
          text.contains('Failed to send OTP')) {
        return 'Failed to send OTP. Check your phone number and try again.';
      }
    }

    return 'Something went wrong during phone verification.';
  }
}
