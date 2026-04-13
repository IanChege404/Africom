import 'package:flutter/material.dart';
import 'package:afri_commerce/constants.dart';
import 'dart:async';
import 'package:afri_commerce/screens/checkout/views/order_confirmation_screen.dart';

class MPesaProcessingScreen extends StatefulWidget {
  final String phone;
  final double amount;

  const MPesaProcessingScreen({
    super.key,
    required this.phone,
    required this.amount,
  });

  @override
  State<MPesaProcessingScreen> createState() => _MPesaProcessingScreenState();
}

class _MPesaProcessingScreenState extends State<MPesaProcessingScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _checkmarkController;
  late Animation<double> _pulseAnimation;

  late Timer _countdownTimer;
  int _secondsRemaining = 120; // 2 minutes

  String _state = 'pending'; // pending, success, error
  String _errorMessage = '';
  String? _phoneNumber;
  double _amount = 0.0;

  @override
  void initState() {
    super.initState();

    // Use passed phone and amount
    _phoneNumber = widget.phone.isNotEmpty ? widget.phone : '+254 712 345 678';
    _amount = widget.amount > 0 ? widget.amount : 5000.0;

    // Setup pulse animation
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Setup checkmark animation
    _checkmarkController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Start countdown timer
    _startCountdown();

    // Simulate payment processing (in real app, this would be API call)
    _simulatePaymentProcessing();
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          _countdownTimer.cancel();
        }
      });
    });
  }

  void _simulatePaymentProcessing() {
    // Simulate M-Pesa processing with delays
    // In real app, you would call M-Pesa API and listen for callback
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          // Randomly succeed or fail for demo purposes
          // Change to always succeed if needed
          _state = 'success';
          _checkmarkController.forward();
        });

        // Auto-navigate to confirmation after 1.5 seconds on success
        if (_state == 'success') {
          Future.delayed(const Duration(milliseconds: 1500), () {
            if (mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const OrderConfirmationScreen(
                    paymentMethod: 'mpesa',
                    success: true,
                  ),
                ),
              );
            }
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _checkmarkController.dispose();
    _countdownTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: _state == 'pending'
            ? _buildPendingState()
            : _state == 'success'
                ? _buildSuccessState()
                : _buildErrorState(),
      ),
    );
  }

  Widget _buildPendingState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // M-Pesa Logo
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFF00B050),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  'M-Pesa',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ),
            const SizedBox(height: defaultPadding * 2),

            // Pulsing Phone Icon
            ScaleTransition(
              scale: _pulseAnimation,
              child: Icon(
                Icons.phone_android,
                size: 80,
                color: const Color(0xFF00B050),
              ),
            ),
            const SizedBox(height: defaultPadding * 2),

            // Message
            Text(
              'Check your phone',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: defaultPadding),

            // Details
            Container(
              padding: const EdgeInsets.all(defaultPadding),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(defaultBorderRadious),
              ),
              child: Column(
                children: [
                  Text(
                    'We\'ve sent a payment request of',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  Text(
                    'KES ${_amount.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: const Color(0xFF00B050),
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  Text(
                    'to $_phoneNumber',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: defaultPadding / 2),
                  Text(
                    'Enter your M-Pesa PIN to continue.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: defaultPadding * 2),

            // Countdown Timer
            Column(
              children: [
                Text(
                  'Request expires in',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  _formatTime(_secondsRemaining),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: _secondsRemaining < 30
                            ? Theme.of(context).colorScheme.error
                            : const Color(0xFF00B050),
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: defaultPadding * 2),

            // Resend Button
            ElevatedButton.icon(
              onPressed: _secondsRemaining == 0
                  ? () {
                      setState(() {
                        _secondsRemaining = 120;
                        _state = 'pending';
                      });
                      _startCountdown();
                      _simulatePaymentProcessing();
                    }
                  : null,
              icon: const Icon(Icons.refresh),
              label: const Text('Resend Request'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Success Checkmark
            ScaleTransition(
              scale: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                    parent: _checkmarkController, curve: Curves.elasticOut),
              ),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: const Color(0xFF00B050),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  size: 60,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: defaultPadding * 2),

            Text(
              'Payment Successful!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF00B050),
                  ),
            ),
            const SizedBox(height: defaultPadding),

            Text(
              'Your payment of KES ${_amount.toStringAsFixed(2)} has been received.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: defaultPadding * 2),

            Text(
              'Redirecting to order confirmation...',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close,
                size: 60,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: defaultPadding * 2),
            Text(
              'Payment Failed',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
            const SizedBox(height: defaultPadding),
            Text(
              _errorMessage.isNotEmpty
                  ? _errorMessage
                  : 'Something went wrong. Please try again.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: defaultPadding * 2),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('Go Back'),
                  ),
                ),
                const SizedBox(width: defaultPadding / 2),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _state = 'pending';
                        _secondsRemaining = 120;
                        _errorMessage = '';
                      });
                      _startCountdown();
                      _simulatePaymentProcessing();
                    },
                    child: const Text('Retry'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}
