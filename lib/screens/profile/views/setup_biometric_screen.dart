import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/providers/settings_provider.dart';

enum BiometricType { fingerprint, faceId }

class SetupBiometricScreen extends StatelessWidget {
  const SetupBiometricScreen({super.key, required this.type});

  final BiometricType type;

  @override
  Widget build(BuildContext context) {
    final isFingerprint = type == BiometricType.fingerprint;
    final title = isFingerprint ? 'Setup Fingerprint' : 'Setup Face ID';
    final icon =
        isFingerprint ? Icons.fingerprint : Icons.face_retouching_natural;
    final description = isFingerprint
        ? 'Use your fingerprint to sign in faster and keep your account secure.'
        : 'Use Face ID to sign in faster and keep your account secure.';

    return Scaffold(
      appBar: AppBar(title: Text(title), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 96, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: defaultPadding),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: defaultPadding / 2),
            Text(
              description,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: defaultPadding * 2),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await context
                      .read<SettingsProvider>()
                      .setBiometricEnabled(true);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('$title enabled')),
                    );
                    context.canPop() ? context.pop() : context.go('/');
                  }
                },
                child: Text(
                    isFingerprint ? 'Enable Fingerprint' : 'Enable Face ID'),
              ),
            ),
            const SizedBox(height: defaultPadding / 2),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go('/'),
                child: const Text('Skip for now'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
