import 'package:flutter_test/flutter_test.dart';
import 'package:multi_agent_account_manager/core/utils/navigation_policy.dart';

void main() {
  group('NavigationPolicy', () {
    const allowed = ['muse.ai', 'accountscenter.meta.com'];

    test('mengizinkan host yang diizinkan dengan https', () {
      expect(
        NavigationPolicy.allows('https://muse.ai/chat', allowed),
        isTrue,
      );
    });

    test('menolak skema http', () {
      expect(
        NavigationPolicy.allows('http://muse.ai/chat', allowed),
        isFalse,
      );
    });

    test('menolak skema javascript:', () {
      expect(
        NavigationPolicy.allows('javascript:alert(1)', allowed),
        isFalse,
      );
    });

    test('menolak skema file:', () {
      expect(
        NavigationPolicy.allows('file:///etc/passwd', allowed),
        isFalse,
      );
    });

    test('menolak host yang hanya mengandung nama terpercaya', () {
      // evil-muse.ai bukan muse.ai — substring check akan lolos, ini tidak.
      expect(
        NavigationPolicy.allows('https://evil-muse.ai/', allowed),
        isFalse,
      );
      expect(
        NavigationPolicy.allows('https://muse.ai.evil.com/', allowed),
        isFalse,
      );
    });

    test('menolak host di luar daftar', () {
      expect(
        NavigationPolicy.allows('https://example.com/', allowed),
        isFalse,
      );
    });

    test('menolak URL yang tidak bisa di-parse', () {
      expect(NavigationPolicy.allows('::::', allowed), isFalse);
    });
  });
}
