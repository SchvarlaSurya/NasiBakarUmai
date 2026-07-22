import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:umai_pos/app/app.dart';

void main() {
  testWidgets('App builds and shows setup screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: UmaiPosApp()));

    expect(find.text('Setup berhasil ✅'), findsOneWidget);
  });
}
