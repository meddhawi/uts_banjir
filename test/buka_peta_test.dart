import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uts_banjir/main.dart';

void main() {
  testWidgets('Buka Peta meneruskan koordinat ke channel Android', (
    tester,
  ) async {
    const channel = MethodChannel('id.ac.unsia.uts_banjir/peta');
    final messenger = tester.binding.defaultBinaryMessenger;
    MethodCall? panggilan;
    messenger.setMockMethodCallHandler(channel, (call) async {
      panggilan = call;
      return 'web';
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(const SiagaBanjirApp());
    await tester.tap(find.text('Titik simulasi A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka Peta'));
    await tester.pumpAndSettle();

    expect(panggilan?.method, 'bukaPeta');
    expect(panggilan?.arguments, {'lintang': -6.164721, 'bujur': 106.845384});
    expect(
      find.text('Titik diteruskan ke OpenStreetMap di browser.'),
      findsOne,
    );
  });
}
