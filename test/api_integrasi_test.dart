import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:metanoia/models/nasabah.dart';
import 'package:metanoia/models/penarikan.dart';
import 'package:metanoia/models/setoran.dart';
import 'package:metanoia/repositories/notifikasi_repository.dart';
import 'package:metanoia/services/api_client.dart';
import 'package:metanoia/services/session_manager.dart';
import 'package:metanoia/services/token_storage.dart';
import 'package:metanoia/utils/formatters.dart';
import 'package:metanoia/utils/riwayat_grouping.dart';

class _MemoryTokenStorage extends TokenStorage {
  String? token;

  _MemoryTokenStorage({this.token});

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String token) async {
    this.token = token;
  }

  @override
  Future<void> clearToken() async {
    token = null;
  }
}

void main() {
  setUpAll(() async {
    await AppFormatters.ensureLocaleInitialized();
  });

  group('ApiClient error mapping', () {
    test('memetakan galat 422 dan fieldErrors dengan benar', () async {
      final storage = _MemoryTokenStorage(token: 'abc');
      final mockClient = MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer abc');
        return http.Response(
          jsonEncode({
            'message': 'Data tidak valid.',
            'errors': {
              'no_telp': ['Nomor telepon atau password salah.'],
            },
          }),
          422,
        );
      });

      final client = ApiClient(
        client: mockClient,
        tokenStorage: storage,
        baseUrl: 'http://127.0.0.1:8000/api',
      );

      await expectLater(
        () => client.post('/penarikan', body: {'nominal': 1000}),
        throwsA(
          isA<ApiException>()
              .having((e) => e.status, 'status', 422)
              .having(
                (e) => e.firstErrorFor('no_telp'),
                'no_telp error',
                'Nomor telepon atau password salah.',
              )
              .having(
                (e) => e.displayMessage,
                'displayMessage',
                'Nomor telepon atau password salah.',
              ),
        ),
      );
    });

    test('401 pada permintaan terautentikasi menghapus sesi dan memanggil handler', () async {
      final storage = _MemoryTokenStorage(token: 'rahasia');
      Session.setNasabah(
        const Nasabah(
          id: 1,
          nama: 'Nasabah Uji',
          noTelp: '08123456789',
          saldo: 10000,
          status: 'aktif',
        ),
      );

      var unauthorizedCalled = false;
      final mockClient = MockClient((request) async {
        return http.Response(jsonEncode({'message': 'Unauthenticated.'}), 401);
      });

      final client = ApiClient(
        client: mockClient,
        tokenStorage: storage,
        baseUrl: 'http://127.0.0.1:8000/api',
        onUnauthorized: () {
          unauthorizedCalled = true;
        },
      );

      await expectLater(
        () => client.get('/me'),
        throwsA(
          isA<ApiException>().having((e) => e.status, 'status', 401),
        ),
      );

      expect(unauthorizedCalled, isTrue);
      expect(storage.token, isNull);
      expect(Session.current, isNull);
    });

    test('memetakan 404, 500, dan kegagalan koneksi', () async {
      final storage = _MemoryTokenStorage();

      final client404 = ApiClient(
        client: MockClient((_) async => http.Response('{}', 404)),
        tokenStorage: storage,
        baseUrl: 'http://127.0.0.1:8000/api',
      );
      await expectLater(
        () => client404.get('/nota/99'),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 404)),
      );

      final client500 = ApiClient(
        client: MockClient((_) async => http.Response('{}', 500)),
        tokenStorage: storage,
        baseUrl: 'http://127.0.0.1:8000/api',
      );
      await expectLater(
        () => client500.get('/me'),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 500)),
      );

      final clientTimeout = ApiClient(
        client: MockClient((_) => throw TimeoutException('timeout')),
        tokenStorage: storage,
        baseUrl: 'http://127.0.0.1:8000/api',
      );
      await expectLater(
        () => clientTimeout.get('/me'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Tidak dapat terhubung ke server.',
          ),
        ),
      );
    });
  });

  group('Format rupiah', () {
    test('memformat nominal ke Rupiah Indonesia', () {
      expect(AppFormatters.rupiah(0), 'Rp 0');
      expect(AppFormatters.rupiah(1500), 'Rp 1.500');
      expect(AppFormatters.rupiah(275000), 'Rp 275.000');
    });
  });

  group('Pengelompokan tanggal riwayat', () {
    test('mengelompokkan setoran berdasarkan tanggal dan menjumlahkan total', () {
      final list = [
        Setoran(
          id: 1,
          notaId: 101,
          tanggal: DateTime(2026, 10, 7, 9, 0),
          items: const [
            SetoranItem(
              kode: 'P10',
              nama: 'Botol Bening',
              berat: 2,
              hargaPerKg: 5000,
              nilai: 12000,
              bagianNasabah: 10000,
              bagianBsse: 2000,
            ),
          ],
          totalNilai: 10000,
          nilaiSetoran: 12000,
          bagianNasabah: 10000,
          bagianBsse: 2000,
        ),
        Setoran(
          id: 2,
          notaId: 102,
          tanggal: DateTime(2026, 10, 7, 14, 30),
          items: const [
            SetoranItem(
              kode: 'K01',
              nama: 'Kertas Putih',
              berat: 5,
              hargaPerKg: 1600,
              nilai: 10000,
              bagianNasabah: 8000,
              bagianBsse: 2000,
            ),
          ],
          totalNilai: 8000,
          nilaiSetoran: 10000,
          bagianNasabah: 8000,
          bagianBsse: 2000,
        ),
        Setoran(
          id: 3,
          notaId: 103,
          tanggal: DateTime(2026, 10, 11, 10, 0),
          items: const [
            SetoranItem(
              kode: 'L01',
              nama: 'Besi',
              berat: 3,
              hargaPerKg: 2700,
              nilai: 9000,
              bagianNasabah: 8100,
              bagianBsse: 900,
            ),
          ],
          totalNilai: 8100,
          nilaiSetoran: 9000,
          bagianNasabah: 8100,
          bagianBsse: 900,
        ),
      ];

      final groups = groupSetoranByDate(list);

      expect(groups.length, 2);
      expect(groups.first.tanggalLabel, 'Minggu, 11 Okt 2026');
      expect(groups.first.totalNilai, 8100);
      expect(groups.last.tanggalLabel, 'Rabu, 7 Okt 2026');
      expect(groups.last.items.length, 2);
      expect(groups.last.totalNilai, 18000);
    });
  });

  group('Turunan notifikasi', () {
    test('menurunkan status hanya dari field status, pesan dinamis, urutan, dan kunci dibaca unik', () {
      final tanggalKeputusanDisetujui = DateTime(2026, 10, 2, 10, 0);
      final penarikanList = [
        Penarikan(
          id: 1,
          nominal: 50000,
          statusRaw: 'disetujui',
          tanggalPengajuan: DateTime(2026, 10, 1, 9, 0),
          tanggalKeputusan: tanggalKeputusanDisetujui,
          tanggalDiserahkan: DateTime(2026, 10, 2, 10, 5),
        ),
        Penarikan(
          id: 2,
          nominal: 25000,
          statusRaw: 'menunggu',
          tanggalPengajuan: DateTime(2026, 10, 3, 8, 0),
        ),
        Penarikan(
          id: 3,
          nominal: 40000,
          statusRaw: 'ditolak',
          catatan: 'Dibatalkan: nasabah batal mengambil',
          tanggalPengajuan: DateTime(2026, 10, 4, 8, 0),
          tanggalKeputusan: DateTime(2026, 10, 4, 12, 0),
        ),
      ];

      final setoranList = [
        Setoran(
          id: 10,
          notaId: 20,
          tanggal: DateTime(2026, 10, 5, 11, 0),
          items: const [],
          totalNilai: 35000,
          nilaiSetoran: 40000,
          bagianNasabah: 35000,
          bagianBsse: 5000,
        ),
      ];

      final items = NotifikasiRepository.deriveNotifications(
        penarikanList: penarikanList,
        setoranList: setoranList,
        readKeys: {'penarikan_1_menunggu'},
      );

      expect(items.length, 4);
      expect(items[0].key, 'setoran_10_berhasil');
      expect(items[0].sudahDibaca, isFalse);

      expect(items[1].key, 'penarikan_3_ditolak');
      expect(items[1].pesan, contains('Dibatalkan: nasabah batal mengambil'));

      expect(items[2].key, 'penarikan_2_menunggu');
      expect(items[2].sudahDibaca, isFalse);

      expect(items[3].key, 'penarikan_1_disetujui');
      expect(items[3].sudahDibaca, isFalse);
      expect(items[3].waktu, tanggalKeputusanDisetujui);
      expect(
        items[3].pesan,
        'Pengajuan penarikan Anda disetujui. Silakan ambil tunai di BSSE pada jam buka.',
      );
    });
  });
}
