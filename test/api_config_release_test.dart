import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:metanoia/config/api_config.dart';
import 'package:metanoia/models/registration_draft.dart';
import 'package:metanoia/screen/otp_verification_screen.dart';
import 'package:metanoia/services/api_client.dart';
import 'package:metanoia/services/token_storage.dart';

class _MemStorage extends TokenStorage {
  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> saveToken(String token) async {}

  @override
  Future<void> clearToken() async {}
}

void main() {
  group('ApiConfig release & debug resolution', () {
    test('debug dan profile tetap memakai bawaan lokal bila API_BASE_URL kosong', () {
      expect(
        ApiConfig.resolveBaseUrl(
          envBaseUrl: '',
          isRelease: false,
          isWeb: true,
        ),
        'http://127.0.0.1:8000/api',
      );
      expect(
        ApiConfig.resolveBaseUrl(
          envBaseUrl: '',
          isRelease: false,
          isWeb: false,
          targetPlatform: TargetPlatform.android,
        ),
        'http://10.0.2.2:8000/api',
      );
      expect(
        ApiConfig.resolveBaseUrl(
          envBaseUrl: '',
          isRelease: false,
          isWeb: false,
          targetPlatform: TargetPlatform.linux,
        ),
        'http://127.0.0.1:8000/api',
      );
    });

    test('rilis tanpa API_BASE_URL mengembalikan string kosong dan bukan localhost', () {
      expect(
        ApiConfig.resolveBaseUrl(
          envBaseUrl: '   ',
          isRelease: true,
          isWeb: false,
          targetPlatform: TargetPlatform.android,
        ),
        '',
      );
      expect(
        ApiConfig.resolveBaseUrl(
          envBaseUrl: 'https://bsse.example.id/api/',
          isRelease: true,
        ),
        'https://bsse.example.id/api',
      );
    });

    test('ApiClient gagal pada setiap metode jika rilis tanpa API_BASE_URL', () async {
      var httpDipanggil = false;
      final client = ApiClient(
        client: MockClient((_) async {
          httpDipanggil = true;
          return http.Response('{}', 200);
        }),
        tokenStorage: _MemStorage(),
        baseUrl: ApiConfig.resolveBaseUrl(envBaseUrl: '', isRelease: true),
        isRelease: true,
        allowHttp: false,
      );

      for (final call in [
        () => client.get('/me', requiresAuth: false),
        () => client.post('/login', body: {}, requiresAuth: false),
        () => client.put('/me', body: {}, requiresAuth: false),
      ]) {
        await expectLater(
          call,
          throwsA(
            isA<ApiException>().having(
              (e) => e.message,
              'message',
              'Alamat server belum dikonfigurasi.',
            ),
          ),
        );
      }

      expect(httpDipanggil, isFalse);
    });

    test('rilis menolak http:// kecuali ALLOW_HTTP=true dan menerima https://', () async {
      var callCount = 0;
      final mockHttp = MockClient((_) async {
        callCount++;
        return http.Response(jsonEncode({'ok': true}), 200);
      });

      final blockedClient = ApiClient(
        client: mockHttp,
        tokenStorage: _MemStorage(),
        baseUrl: 'http://bsse.example.id/api',
        isRelease: true,
        allowHttp: false,
      );

      await expectLater(
        () => blockedClient.get('/jenis-sampah', requiresAuth: false),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Alamat server harus https.',
          ),
        ),
      );
      expect(callCount, 0);

      final allowedHttpClient = ApiClient(
        client: mockHttp,
        tokenStorage: _MemStorage(),
        baseUrl: 'http://bsse.example.id/api',
        isRelease: true,
        allowHttp: true,
      );
      final resHttp = await allowedHttpClient.get(
        '/jenis-sampah',
        requiresAuth: false,
      );
      expect(resHttp['ok'], isTrue);
      expect(callCount, 1);

      final httpsClient = ApiClient(
        client: mockHttp,
        tokenStorage: _MemStorage(),
        baseUrl: 'https://bsse.example.id/api',
        isRelease: true,
        allowHttp: false,
      );
      final resHttps = await httpsClient.get(
        '/jenis-sampah',
        requiresAuth: false,
      );
      expect(resHttps['ok'], isTrue);
      expect(callCount, 2);
    });

    test('OTP_UJI default hanya true di debug dan mengikuti env bila ditentukan', () {
      expect(
        ApiConfig.resolveOtpUji(isDebug: true, hasEnvOtpUji: false, envOtpUji: false),
        isTrue,
      );
      expect(
        ApiConfig.resolveOtpUji(isDebug: false, hasEnvOtpUji: false, envOtpUji: false),
        isFalse,
      );
      expect(
        ApiConfig.resolveOtpUji(isDebug: false, hasEnvOtpUji: true, envOtpUji: true),
        isTrue,
      );
      expect(
        ApiConfig.resolveOtpUji(isDebug: true, hasEnvOtpUji: true, envOtpUji: false),
        isFalse,
      );

      expect(
        ApiConfig.shouldShowDebugOtpHint(isDebug: true, otpUjiValue: true),
        isTrue,
      );
      expect(
        ApiConfig.shouldShowDebugOtpHint(isDebug: false, otpUjiValue: true),
        isFalse,
      );
      expect(
        ApiConfig.shouldShowDebugOtpHint(isDebug: true, otpUjiValue: false),
        isFalse,
      );
    });
  });

  group('OtpVerificationScreen OTP_UJI & mode rilis', () {
    const draft = RegistrationDraft(
      noTelp: '081200000001',
      password: 'PasswordKuat123',
      passwordConfirmation: 'PasswordKuat123',
    );

    testWidgets('mode debug dengan OTP_UJI true menampilkan SnackBar mode uji', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OtpVerificationScreen(
            phoneNumber: '081200000001',
            registrationDraft: draft,
            otpUjiOverride: true,
            isDebugOverride: true,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Mode uji: kode OTP 123456'), findsOneWidget);
    });

    testWidgets(
      'mode rilis dengan OTP_UJI true tidak menampilkan SnackBar mode uji namun tetap memverifikasi OTP uji',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: OtpVerificationScreen(
              phoneNumber: '081200000001',
              registrationDraft: draft,
              otpUjiOverride: true,
              isDebugOverride: false,
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Mode uji: kode OTP 123456'), findsNothing);

        final fields = find.byType(TextField);
        expect(fields, findsNWidgets(6));
        const otp = '123456';
        for (var i = 0; i < 6; i++) {
          await tester.enterText(fields.at(i), otp[i]);
        }

        await tester.tap(find.text('Kirim'));
        await tester.pumpAndSettle();

        expect(find.byType(OtpVerificationScreen), findsNothing);
      },
    );

    testWidgets(
      'bila OTP_UJI false menampilkan SnackBar belum tersedia dan tidak melanjutkan pendaftaran',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: OtpVerificationScreen(
              phoneNumber: '081200000001',
              registrationDraft: draft,
              otpUjiOverride: false,
              isDebugOverride: false,
            ),
          ),
        );
        await tester.pump();

        expect(
          find.text('Verifikasi OTP belum tersedia. Hubungi petugas BSSE.'),
          findsOneWidget,
        );

        final fields = find.byType(TextField);
        const otp = '123456';
        for (var i = 0; i < 6; i++) {
          await tester.enterText(fields.at(i), otp[i]);
        }

        await tester.tap(find.text('Kirim'));
        await tester.pump();

        expect(find.byType(OtpVerificationScreen), findsOneWidget);
        expect(
          find.text('Verifikasi OTP belum tersedia. Hubungi petugas BSSE.'),
          findsOneWidget,
        );
      },
    );
  });
}
