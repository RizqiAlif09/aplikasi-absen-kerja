import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadir_tepat/main.dart';
import 'package:hadir_tepat/services/attendance_api.dart';

void main() {
  testWidgets('login screen renders worker credentials fields', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(onSignIn: (_, __) async {}),
      ),
    );

    expect(find.text('ID pekerja'), findsOneWidget);
    expect(find.text('PIN'), findsOneWidget);
  });

  testWidgets('rejected emulator attendance is not shown as successful',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ResultScreen(
          response: {
            'status': 'rejected_mock_location',
            'verificationMode': 'mock',
            'serverTime': '2026-12-01T10:00:00.000Z',
            'event': {
              'eventType': 'check_in',
              'result': 'rejected_mock_location'
            },
          },
        ),
      ),
    );

    expect(find.text('Absensi tidak tercatat'), findsOneWidget);
    expect(find.text('Lokasi emulator/simulasi ditolak'), findsOneWidget);
    expect(
      find.text('Absensi ditolak server dan tidak masuk ke riwayat kehadiran.'),
      findsOneWidget,
    );
  });

  testWidgets('notification page reflects current attendance state',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: NotificationsScreen(
          today: {
            'workDate': '2026-12-01',
            'attendance': {'checkInAt': '2026-12-01T01:00:00.000Z'},
          },
          corrections: const [],
        ),
      ),
    );

    expect(find.text('Jangan lupa absen keluar'), findsOneWidget);
    expect(find.text('Pantau pengajuan koreksi'), findsOneWidget);
    expect(find.textContaining('Notifikasi push belum diaktifkan'),
        findsOneWidget);
  });

  testWidgets('change PIN screen validates confirmation before submission',
      (tester) async {
    final api = AttendanceApi();
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(home: ChangePinScreen(api: api)),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'old-pin');
    await tester.enterText(find.byType(TextFormField).at(1), '1234');
    await tester.enterText(find.byType(TextFormField).at(2), '4321');
    await tester.ensureVisible(find.text('Simpan PIN baru'));
    await tester.tap(find.text('Simpan PIN baru'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi PIN belum cocok.'), findsOneWidget);
  });
}
