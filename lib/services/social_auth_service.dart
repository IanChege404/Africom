import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:afri_commerce/services/api_service.dart';

class SocialAuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  /// Sign in with Apple.
  /// Returns a map with user data on success, or throws on failure.
  static Future<Map<String, dynamic>> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final idToken = appleCredential.identityToken;
      if (idToken == null) {
        throw Exception('Failed to get Apple identity token');
      }

      // Send to backend for verification and user creation/login
      final response = await ApiService.post('/auth/apple', {
        'identityToken': idToken,
        'authorizationCode': appleCredential.authorizationCode,
        'email': appleCredential.email,
        'givenName': appleCredential.givenName,
        'familyName': appleCredential.familyName,
      });

      return {
        'token': response['token'] as String?,
        'user': response['user'] as Map<String, dynamic>?,
      };
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        throw Exception('Sign in with Apple was canceled');
      }
      throw Exception('Apple sign in failed: ${e.message}');
    } catch (e) {
      if (e.toString().contains('canceled')) {
        rethrow;
      }
      throw Exception('Apple sign in failed: $e');
    }
  }

  /// Sign in with Google.
  /// Returns a map with user data on success, or throws on failure.
  static Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw Exception('Sign in with Google was canceled');
      }

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;

      if (idToken == null) {
        throw Exception('Failed to get Google ID token');
      }

      // Send to backend for verification and user creation/login
      final response = await ApiService.post('/auth/google', {
        'idToken': idToken,
        'accessToken': accessToken,
        'email': googleUser.email,
        'displayName': googleUser.displayName,
        'photoUrl': googleUser.photoUrl,
      });

      return {
        'token': response['token'] as String?,
        'user': response['user'] as Map<String, dynamic>?,
      };
    } catch (e) {
      if (e.toString().contains('canceled') ||
          e.toString().contains('cancelled')) {
        throw Exception('Sign in with Google was canceled');
      }
      throw Exception('Google sign in failed: $e');
    }
  }

  /// Sign out from Google
  static Future<void> signOutGoogle() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Ignore sign out errors
    }
  }

  /// Sign out from Apple (no-op, Apple handles this via OS)
  static Future<void> signOutApple() async {
    // Apple doesn't require explicit sign-out
  }
}
