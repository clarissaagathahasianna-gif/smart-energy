import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:smartenergy/core/theme.dart';
import 'package:smartenergy/models/energy_log.dart';
import 'package:smartenergy/screens/auth/login_screen.dart';
import 'package:smartenergy/screens/logs/log_form_screen.dart';

/// Bungkus halaman dengan MaterialApp + lokalisasi Indonesia seperti app asli.
Widget wrap(Widget child) => MaterialApp(
  theme: buildTheme(),
  locale: const Locale('id', 'ID'),
  supportedLocales: const [Locale('id', 'ID')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: child,
);

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  // Layar tinggi agar seluruh form terlihat tanpa scroll.
  void phoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
  }

  testWidgets('Login kosong menampilkan pesan validasi', (tester) async {
    phoneSize(tester);
    await tester.pumpWidget(wrap(const LoginScreen()));
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
  });

  testWidgets('Form catatan: validasi wajib dan preview kWh', (tester) async {
    phoneSize(tester);
    await tester.pumpWidget(wrap(const LogFormScreen()));

    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pump();
    expect(find.text('Nama perangkat wajib diisi'), findsOneWidget);
    expect(find.text('Pilih kategori'), findsOneWidget);
    expect(find.text('Daya wajib diisi'), findsOneWidget);
    expect(find.text('Durasi wajib diisi'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Daya'), '840');
    await tester.enterText(find.widgetWithText(TextFormField, 'Durasi'), '8');
    await tester.pump();
    expect(find.text('840 W × 8 jam ÷ 1000'), findsOneWidget);
    expect(find.textContaining('6,72'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Durasi'), '25');
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pump();
    expect(find.text('Maksimal 24 jam per hari'), findsOneWidget);
  });

  testWidgets('Form mode ubah terisi data lama', (tester) async {
    phoneSize(tester);
    final log = EnergyLog(
      id: 'x',
      deviceName: 'Kulkas',
      category: 'Pendingin',
      powerWatt: 1200,
      durationHours: 24,
      energyKwh: 28.8,
      recordedAt: DateTime(2026, 12, 1),
    );
    await tester.pumpWidget(wrap(LogFormScreen(initial: log)));

    expect(find.text('Ubah catatan'), findsOneWidget);
    expect(find.text('Kulkas'), findsOneWidget);
    expect(find.text('Pendingin'), findsOneWidget);
    expect(find.text('1200'), findsOneWidget);
    expect(find.text('Selasa, 1 Desember 2026'), findsOneWidget);
    expect(find.text('Simpan perubahan'), findsOneWidget);
  });
}
