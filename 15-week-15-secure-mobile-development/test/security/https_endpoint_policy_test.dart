import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_mobile_development/security/https_endpoint_policy.dart';

void main() {
  group('HttpsEndpointPolicy', () {
    const allowedHosts = {'api.example.test'};

    test('allows HTTPS on the approved host and default port', () {
      expect(
        HttpsEndpointPolicy.allows(
          Uri.parse('https://api.example.test/v1/notes'),
          allowedHosts,
        ),
        isTrue,
      );
    });

    test('rejects cleartext HTTP', () {
      expect(
        HttpsEndpointPolicy.allows(
          Uri.parse('http://api.example.test/v1/notes'),
          allowedHosts,
        ),
        isFalse,
      );
    });

    test('rejects an unapproved host and embedded user information', () {
      expect(
        HttpsEndpointPolicy.allows(
          Uri.parse('https://attacker.example.test/v1/notes'),
          allowedHosts,
        ),
        isFalse,
      );
      expect(
        HttpsEndpointPolicy.allows(
          Uri.parse('https://user:pass@api.example.test/v1/notes'),
          allowedHosts,
        ),
        isFalse,
      );
    });
  });
}
