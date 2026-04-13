import 'package:flutter/material.dart';

class User {
  final String id;
  final String name;
  final String email;
  final String? profileImage;
  final String? phone;
  final String? address;
  final String? country;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.profileImage,
    this.phone,
    this.address,
    this.country,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? profileImage,
    String? phone,
    String? address,
    String? country,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      country: country ?? this.country,
    );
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
  String? _tempOtp;
  int _otpResendCountdown = 0;
  bool _isPhoneChangeFlow = false;
  bool _phoneChangeVerified = false;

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

  AuthProvider() {
    _checkExistingSession();
  }

  Future<void> _checkExistingSession() async {
    // In a real app, check SharedPreferences or keychain for existing token
    _user = null;
    _token = null;
    notifyListeners();
  }

  void setCountryCode(String code) {
    _countryCode = code;
    notifyListeners();
  }

  Future<void> loginWithPhone(String phone, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      // Mock validation
      if (phone.isEmpty || password.isEmpty) {
        throw 'Invalid phone or password';
      }

      if (phone.length < 9) {
        throw 'Phone number must be at least 9 digits';
      }

      _tempPhone = '${_countryCode ?? '+255'}$phone';
      _error = null;

      // Move to OTP verification
      await _requestOtp();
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
      // Simulate OTP request
      await Future.delayed(const Duration(seconds: 1));

      // Mock OTP code for development (in real app, sent via SMS)
      _tempOtp = '123456';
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
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      _otpResendCountdown--;
      notifyListeners();
      return _otpResendCountdown > 0;
    });
  }

  Future<void> verifyOtp(String otp) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      if (otp.isEmpty) {
        throw 'Please enter OTP';
      }

      if (otp.length != 6) {
        throw 'OTP must be 6 digits';
      }

      // Mock OTP verification (in real app, verify with backend)
      if (otp == _tempOtp) {
        if (_isPhoneChangeFlow && _user != null) {
          _user = _user!.copyWith(phone: _tempPhone);
          _phoneChangeVerified = true;
          _isPhoneChangeFlow = false;
        } else {
          _token = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
          _user = User(
            id: '1',
            name: 'User',
            email: '',
            phone: _tempPhone,
            country: _countryCode,
          );
        }
        _error = null;
      } else {
        throw 'Invalid OTP';
      }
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

  Future<void> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      // Mock validation
      if (email.isEmpty || password.isEmpty) {
        throw 'Invalid credentials';
      }

      _token = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
      _user = User(
        id: '1',
        name: 'John Doe',
        email: email,
        profileImage: null,
        phone: '+255712345678',
      );

      // In a real app, store token in secure storage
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

  Future<void> signup(String name, String phone, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      if (name.isEmpty || phone.isEmpty || password.isEmpty) {
        throw 'All fields are required';
      }

      if (phone.length < 9) {
        throw 'Phone number must be at least 9 digits';
      }

      _tempPhone = '${_countryCode ?? '+255'}$phone';
      _error = null;

      // Move to OTP verification
      await _requestOtp();
    } catch (e) {
      _error = e.toString();
      _token = null;
      _user = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Simulate API call for logout
      await Future.delayed(const Duration(milliseconds: 500));

      _user = null;
      _token = null;
      _error = null;
      _tempPhone = null;
      _tempOtp = null;
      _otpResendCountdown = 0;
      _isPhoneChangeFlow = false;
      _phoneChangeVerified = false;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile(
      String name, String? phone, String? address) async {
    if (_user == null) return;

    try {
      _user = _user!.copyWith(
        name: name,
        phone: phone ?? _user!.phone,
        address: address,
      );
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
}
