import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/providers/seller_verification_provider.dart';
import 'package:afri_commerce/models/seller_verification_model.dart';

class SellerVerificationScreen extends StatefulWidget {
  const SellerVerificationScreen({Key? key}) : super(key: key);

  @override
  State<SellerVerificationScreen> createState() =>
      _SellerVerificationScreenState();
}

class _SellerVerificationScreenState extends State<SellerVerificationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SellerVerificationProvider>().getVerification('seller_001');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seller Verification'),
        elevation: 0,
      ),
      body: Consumer<SellerVerificationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final verification = provider.verification;
          if (verification == null) {
            return const Center(child: Text('No verification data'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatusCard(verification),
                const SizedBox(height: 24),
                _buildBusinessInfo(verification),
                const SizedBox(height: 24),
                _buildOwnerInfo(verification),
                const SizedBox(height: 24),
                _buildBankingInfo(verification),
                const SizedBox(height: 24),
                _buildDocuments(verification),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusCard(SellerVerificationModel verification) {
    late Color statusColor;
    late String statusText;
    late IconData statusIcon;

    if (verification.isApproved) {
      statusColor = Colors.green;
      statusText = 'Verified';
      statusIcon = Icons.check_circle;
    } else if (verification.isInReview) {
      statusColor = Colors.blue;
      statusText = 'In Review';
      statusIcon = Icons.hourglass_empty;
    } else if (verification.isRejected) {
      statusColor = Colors.red;
      statusText = 'Rejected';
      statusIcon = Icons.cancel;
    } else {
      statusColor = Colors.orange;
      statusText = 'Pending';
      statusIcon = Icons.info;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        border: Border.all(color: statusColor.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(statusIcon, color: statusColor, size: 48),
          const SizedBox(height: 12),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
          if (verification.verifiedAt != null) ...[
            const SizedBox(height: 8),
            Text(
              'Verified on ${verification.verifiedAt!.toString().split(' ')[0]}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
          if (verification.isRejected &&
              verification.rejectionReason != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rejection Reason',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(verification.rejectionReason!),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBusinessInfo(SellerVerificationModel verification) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Business Information',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),
        _buildInfoField('Business Name', verification.businessName),
        _buildInfoField(
            'Registration Number', verification.businessRegistration),
        _buildInfoField('Tax ID', verification.taxIdentificationNumber),
        _buildInfoField('Address', verification.businessAddress),
        _buildInfoField('Phone', verification.businessPhone),
      ],
    );
  }

  Widget _buildOwnerInfo(SellerVerificationModel verification) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Owner Information',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),
        _buildInfoField('Owner Name', verification.ownerName),
        _buildInfoField('ID Number', verification.ownerIdNumber),
        _buildInfoField('ID Type', verification.ownerIdType),
      ],
    );
  }

  Widget _buildBankingInfo(SellerVerificationModel verification) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Banking Information',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            if (verification.isApproved)
              TextButton(
                onPressed: () {},
                child: const Text('Edit'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _buildInfoField(
          'Account Name',
          verification.bankAccountName ?? 'Not provided',
        ),
        _buildInfoField(
          'Account Number',
          verification.bankAccountNumber ?? 'Not provided',
        ),
        _buildInfoField(
          'Bank Code',
          verification.bankCode ?? 'Not provided',
        ),
      ],
    );
  }

  Widget _buildDocuments(SellerVerificationModel verification) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Documents',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),
        _buildDocumentSection(
            'Business Documents', verification.businessDocuments),
        const SizedBox(height: 16),
        _buildDocumentSection('Owner Documents', verification.ownerDocuments),
      ],
    );
  }

  Widget _buildDocumentSection(String title, List<String> documents) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: documents.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                leading: const Icon(Icons.description),
                title: Text('Document ${index + 1}'),
                trailing: const Icon(Icons.open_in_new),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Opening document...')),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildInfoField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
