import 'package:flutter/material.dart';
import 'dart:async';
import 'package:afri_commerce/services/api_service.dart';
import 'package:afri_commerce/services/social_auth_service.dart';

class User {
  final String id;
  final String name;
  final String email;
  final String? profileImage;
  final String? phone;
  final String? address;
  final String? country;
  final String? authProvider;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.profileImage,
    this.phone,
    this.address,
    this.country,
    this.authProvider,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? profileImage,
    String? phone,
    String? address,
    String? country,
    String? authProvider,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      country: country ?? this.country,
      authProvider: authProvider ?? this.authProvider,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      profileImage: json['profileImage'],
      phone: json['phone'],
      address: json['address'],
      country: json['country'],
      authProvider: json['authProvider'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'profileImage': profileImage,
      'phone': phone,
      'address': address,
      'country': country,
      'authProvider': authProvider,
    };
  }
}

class AuthProvider extends ChangeNotifier {
  User? _user;
  String? _token;
  bool _isLoading = false;
  String? _error;

  // Phone authentication specific
  String? _tempPhone;
  String? _countryCode = '+255'; // Default to Tanzania
  int _otpResendCountdown = 0;
  bool _isPhoneChangeFlow = false;
  bool _phoneChangeVerified = false;
  Timer? _otpCountdownTimer;
  bool _isSignupFlow = false;
  String? _tempName;
  String? _tempPassword;

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _token != null && _user != null;

  String? get tempPhone => _tempPhone;
  String? get countryCode => _countryCode;
  int get otpResendCountdown => _otpResendCountdown;
  bool get isPhoneChangeFlow => _isPhoneChangeFlow;
  bool get phoneChangeVerified => _phoneChangeVerified;
  bool get isSignupFlow => _isSignupFlow;
  String? get tempName => _tempName;
  String? get tempPassword => _tempPassword;

  AuthProvider() {
    _checkExistingSession();
  }

  Future<void> _checkExistingSession() async {
    // In a real app, check SharedPreferences or secure storage for existing token
    _user = null;
    _token = null;
    notifyListeners();
  }

  void setCountryCode(String code) {
    _countryCode = code;
  }

  // ──────────────────────────────────────────────
  //  Phone + Password login → OTP flow
  // ──────────────────────────────────────────────

  Future<void> loginWithPhone(String phone, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (phone.isEmpty) {
        throw 'Phone number is required';
      }

      _tempPhone = '${_countryCode ?? '+255'}$phone';

      final response = await ApiService.post(
        '/auth/login',
        {'phone': _tempPhone, 'password': password},
      );

      if (response['success'] != false) {
        _error = null;
        await _requestOtp();
      } else {
        throw response['error'] ?? 'Login failed';
      }
    } catch (e) {
      _error = e.toString();
      _token = null;
      _user = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _requestOtp() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Dev mode: hardcoded OTP. Replace with real SMS API before production.
      await Future.delayed(const Duration(seconds: 1));
      _otpResendCountdown = 60;
      _startOtpCountdown();

      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> requestPhoneChangeOtp(String phone) async {
    if (_user == null) {
      _error = 'Please login first';
      notifyListeners();
      return;
    }

    _isPhoneChangeFlow = true;
    _phoneChangeVerified = false;
    _tempPhone = phone;
    _error = null;
    notifyListeners();

    await _requestOtp();
  }

  void _startOtpCountdown() {
    _otpCountdownTimer?.cancel();
    _otpCountdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _otpResendCountdown--;
      notifyListeners();
      if (_otpResendCountdown <= 0) {
        _otpCountdownTimer?.cancel();
        _otpCountdownTimer = null;
      }
    });
  }

  Future<void> verifyOtp(String otp) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (otp.isEmpty || otp.length != 6) {
        throw 'OTP must be 6 digits';
      }

      final response = await ApiService.post(
        '/auth/verify-otp',
        {'phone': _tempPhone, 'otp': otp},
      );

      final tokens = response['tokens'] as Map<String, dynamic>?;
      final accessToken = tokens?['accessToken'] as String?;
      if (accessToken == null) {
        throw response['error'] ?? 'OTP verification failed';
      }

      _token = accessToken;
      ApiService.setToken(_token!);

      _user = User.fromJson(response['user'] as Map<String, dynamic>);

      if (_isPhoneChangeFlow) {
        _phoneChangeVerified = true;
        _isPhoneChangeFlow = false;
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
      if (!_isPhoneChangeFlow) {
        _token = null;
        _user = null;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void consumePhoneChangeVerification() {
    _phoneChangeVerified = false;
    notifyListeners();
  }

  Future<void> resendOtp() async {
    if (_otpResendCountdown > 0) {
      _error = 'Please wait before requesting a new OTP';
      notifyListeners();
      return;
    }

    await _requestOtp();
  }

  // ──────────────────────────────────────────────
  //  Email login
  // ──────────────────────────────────────────────

  Future<void> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    _isSignupFlow = false;
    notifyListeners();

    try {
      final response = await ApiService.post('/auth/login-email', {
        'email': email,
        'password': password,
      });

      if (response['success'] == false) {
        throw response['error'] ?? 'Invalid credentials';
      }

      _token = response['token'];
      ApiService.setToken(_token!);

      if (response['user'] != null) {
        _user = User.fromJson(response['user']);
      } else {
        throw 'Invalid server response';
      }

      _error = null;
    } catch (e) {
      _error = e.toString();
      _token = null;
      _user = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────
  //  Phone signup → OTP flow
  // ──────────────────────────────────────────────

  Future<void> signup(String name, String phone, String password) async {
    _isLoading = true;
    _error = null;
    _isSignupFlow = true;
    notifyListeners();

    try {
      if (name.isEmpty || phone.isEmpty || password.isEmpty) {
        throw 'All fields are required';
      }

      if (phone.length < 9) {
        throw 'Phone number must be at least 9 digits';
      }

      _tempName = name;
      _tempPassword = password;
      _tempPhone = '${_countryCode ?? '+255'}$phone';

      // Register with server, then request OTP
      final response = await ApiService.post('/auth/signup', {
        'name': name,
        'phone': _tempPhone,
        'password': password,
      });

      if (response['success'] == false) {
        throw response['error'] ?? 'Signup failed';
      }

      _error = null;
      await _requestOtp();
    } catch (e) {
      _error = e.toString();
      _token = null;
      _user = null;
      _isSignupFlow = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────
  //  Social login — Apple
  // ──────────────────────────────────────────────

  Future<void> signInWithApple() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await SocialAuthService.signInWithApple();

      final token = result['token'];
      if (token == null) {
        throw 'Apple sign in failed: no token received';
      }

      _token = token as String;
      ApiService.setToken(_token!);

      final userData = result['user'] as Map<String, dynamic>?;
      if (userData != null) {
        _user = User.fromJson(userData);
      } else {
        throw 'Apple sign in failed: no user data';
      }

      _error = null;
    } catch (e) {
      final message = e.toString();
      if (message.contains('canceled') || message.contains('cancelled')) {
        _error = null;
      } else {
        _error = message.replaceFirst('Exception: ', '');
      }
      _token = null;
      _user = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────
  //  Social login — Google
  // ──────────────────────────────────────────────

  Future<void> signInWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await SocialAuthService.signInWithGoogle();

      final token = result['token'];
      if (token == null) {
        throw 'Google sign in failed: no token received';
      }

      _token = token as String;
      ApiService.setToken(_token!);

      final userData = result['user'] as Map<String, dynamic>?;
      if (userData != null) {
        _user = User.fromJson(userData);
      } else {
        throw 'Google sign in failed: no user data';
      }

      _error = null;
    } catch (e) {
      final message = e.toString();
      if (message.contains('canceled') || message.contains('cancelled')) {
        _error = null;
      } else {
        _error = message.replaceFirst('Exception: ', '');
      }
      _token = null;
      _user = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────
  //  Logout
  // ──────────────────────────────────────────────

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_token != null) {
        await ApiService.post('/auth/logout', {}, requireAuth: true)
            .catchError((_) => <String, dynamic>{'success': true});
      }

      await SocialAuthService.signOutGoogle();

      _user = null;
      _token = null;
      _error = null;
      _tempPhone = null;
      _otpResendCountdown = 0;
      _isPhoneChangeFlow = false;
      _phoneChangeVerified = false;
      _otpCountdownTimer?.cancel();
      _otpCountdownTimer = null;

      ApiService.setToken('');
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _otpCountdownTimer?.cancel();
    super.dispose();
  }

  // ──────────────────────────────────────────────
  //  Profile
  // ──────────────────────────────────────────────

  Future<void> updateProfile(
      String name, String? phone, String? address) async {
    if (_user == null) return;

    try {
      await ApiService.put(
        '/auth/profile',
        {
          'name': name,
          'phone': phone,
          'address': address,
        },
        requireAuth: true,
      );

      _user = _user!.copyWith(
        name: name,
        phone: phone ?? _user!.phone,
        address: address,
      );
      _isSignupFlow = false;
      _tempName = null;
      _tempPassword = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ──────────────────────────────────────────────
  //  Account deletion (required by Apple & Google)
  // ──────────────────────────────────────────────

  Future<bool> deleteAccount() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.delete(
        '/auth/account',
        requireAuth: true,
      );

      if (response['success'] != true) {
        throw response['error'] ?? 'Failed to delete account';
      }

      // Clear all local data
      _user = null;
      _token = null;
      _tempPhone = null;
      _otpResendCountdown = 0;
      _isPhoneChangeFlow = false;
      _phoneChangeVerified = false;
      _isSignupFlow = false;
      _tempName = null;
      _tempPassword = null;
      _otpCountdownTimer?.cancel();
      _otpCountdownTimer = null;

      await SocialAuthService.signOutGoogle();
      ApiService.setToken('');

      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
