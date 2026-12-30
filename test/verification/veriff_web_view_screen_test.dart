import 'package:flutter_test/flutter_test.dart';
import 'package:travel_seluna_app/features/verification/presentation/screen/veriff_web_view_screen.dart';

void main() {
  test('recognises the pages Veriff returns to', () {
    expect(
      VeriffWebViewScreen.isReturnUrl(
        'https://api.example.com/api/v1/verification/complete',
      ),
      isTrue,
    );
    expect(
      VeriffWebViewScreen.isReturnUrl(
        'http://1.2.3.4:5003/api/v1/verification/complete?id=x',
      ),
      isTrue,
    );
    expect(
      VeriffWebViewScreen.isReturnUrl('seluna://verification-complete'),
      isTrue,
    );
    expect(
      VeriffWebViewScreen.isReturnUrl(
        'intent://verification-complete#Intent;scheme=seluna;end',
      ),
      isTrue,
    );
  });

  test('keeps Veriff pages inside the web view', () {
    expect(
      VeriffWebViewScreen.isReturnUrl('https://alchemy.veriff.com/v/abc'),
      isFalse,
    );
    expect(
      VeriffWebViewScreen.isReturnUrl('https://magic.veriff.me/complete'),
      isFalse,
    );
  });
}
