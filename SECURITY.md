# Security Policy

## Reporting a Vulnerability

If you discover a security vulnerability within Afri Commerce, please send an email to [SECURITY_EMAIL_PLACEHOLDER]. All security vulnerabilities will be promptly addressed.

Please include the following information in your report:

- Type of vulnerability (e.g., SQL injection, XSS, authentication bypass)
- Full paths of source files related to the vulnerability
- Location of the affected source code (tag/branch/commit or direct URL)
- Any special configuration required to reproduce the issue
- Step-by-step instructions to reproduce the issue
- Proof-of-concept or exploit code (if possible)
- Impact assessment

## Security Best Practices

This app handles sensitive data including payment information, personal addresses, and authentication credentials. Follow these practices:

### API & Network
- **Always use HTTPS** for all API calls
- **Validate SSL certificates** — never disable certificate pinning in production
- **Rotate JWT tokens** securely and implement refresh token flow
- **Never hardcode API keys** — use environment variables via `flutter_dotenv`

### Data Storage
- **Encrypt sensitive data in Hive** using `encryptionCipher`
- **Never store raw payment card data** — delegate to payment provider (Stripe, M-Pesa SDK)
- **Use `flutter_secure_storage`** for tokens and credentials instead of SharedPreferences
- **Clear sensitive data on logout** from all storage backends

### Code Obfuscation
- Enable obfuscation for release builds:
  ```bash
  flutter build apk --obfuscate --split-debug-info=build/debug-info
  flutter build ios --obfuscate --split-debug-info=build/debug-info
  ```

### App Signing
- **Android:** Configure release keystore in `android/key.properties` (never commit this file)
- **iOS:** Set up proper code signing certificates in Xcode

### Authentication
- Implement rate limiting on login/OTP attempts
- Never store plain-text passwords
- Use biometric authentication as a second factor where supported
- Invalidate sessions on password change

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 1.0.x   | :white_check_mark: |

## Dependencies

Regularly audit dependencies for known vulnerabilities:

```bash
flutter pub outdated
dart pub audit
```

Review the `pubspec.lock` for any packages with known CVEs before each release.
