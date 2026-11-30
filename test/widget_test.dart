import 'package:flutter_test/flutter_test.dart';

import 'package:photobooth/main.dart';

void main() {
  testWidgets('Splash lalu beranda SweetBooth tampil', (tester) async {
    await tester.pumpWidget(const SweetBoothApp());
    expect(find.text('SweetBooth'), findsOneWidget); // splash

    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 400)); // transisi fade

    expect(find.textContaining('Mulai Foto'), findsOneWidget);
    expect(find.text('Galeri Foto'), findsOneWidget);
  });
}