import 'package:flutter/foundation.dart';
import 'package:afri_commerce/models/seller_verification_model.dart';

class SellerVerificationProvider extends ChangeNotifier {
  SellerVerificationModel? _verification;
  List<SellerVerificationModel> _verifications = [];
  bool _isLoading = false;
  String? _error;

  SellerVerificationModel? get verification => _verification;
  List<SellerVerificationModel> get verifications => _verifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> getVerification(String sellerId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      _verification = SellerVerificationModel(
        id: 'ver_001',
        sellerId: sellerId,
        businessName: 'Fashion Boutique Ltd',
        businessRegistration: 'REG-2020-001234',
        taxIdentificationNumber: 'TIN-987654321',
        businessAddress: 'Nairobi, Kenya',
        businessPhone: '+254 712 345678',
        ownerName: 'Jane Kamau',
        ownerIdNumber: 'ID-123456789',
        ownerIdType: 'national_id',
        businessDocuments: [
          'https://example.com/cert.pdf',
          'https://example.com/license.pdf'
        ],
        ownerDocuments: [
          'https://example.com/id_front.pdf',
          'https://example.com/id_back.pdf'
        ],
        status: VerificationStatus.approved,
        submittedAt: DateTime(2020, 3, 15),
        verifiedAt: DateTime(2020, 3, 20),
        bankAccountNumber: '0123456789',
        bankAccountName: 'Fashion Boutique Ltd',
        bankCode: 'EQBLKE22',
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> submitVerification(SellerVerificationModel verification) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 800));

      _verification = verification.copyWith(
        status: VerificationStatus.inReview,
        submittedAt: DateTime.now(),
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resubmitVerification(
      SellerVerificationModel verification) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 800));

      _verification = verification.copyWith(
        status: VerificationStatus.inReview,
        submittedAt: DateTime.now(),
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  bool canEditVerification() {
    if (_verification == null) return true;
    return _verification!.isRejected || _verification!.isPending;
  }

  Future<void> updateBankDetails(
      String accountNumber, String accountName, String bankCode) async {
    try {
      if (_verification != null) {
        _verification = _verification!.copyWith(
          bankAccountNumber: accountNumber,
          bankAccountName: accountName,
          bankCode: bankCode,
        );
        notifyListeners();
      }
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
