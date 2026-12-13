import '../models/nasabah.dart';
import '../repositories/notifikasi_repository.dart';
import 'api_client.dart';
import 'session_manager.dart';
import 'token_storage.dart';

class AuthService {
  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  AuthService({ApiClient? apiClient, TokenStorage? tokenStorage})
    : _apiClient = apiClient ?? ApiClient.instance,
      _tokenStorage = tokenStorage ?? TokenStorage.instance;

  static final AuthService instance = AuthService();

  Future<Nasabah> login({
    required String noTelp,
    required String password,
  }) async {
    final json = await _apiClient.post(
      '/login',
      body: {'no_telp': noTelp, 'password': password},
      requiresAuth: false,
    );

    final token = (json['token'] ?? '').toString();
    if (token.isEmpty) {
      throw const ApiException(message: 'Token autentikasi tidak ditemukan.');
    }

    await _tokenStorage.saveToken(token);

    final rawNasabah = json['nasabah'];
    if (rawNasabah is Map<String, dynamic>) {
      Session.setNasabah(Nasabah.fromJson(rawNasabah));
    }

    try {
      return await fetchMe();
    } on ApiException catch (e) {
      if (e.status == 401) rethrow;
      final current = Session.current;
      if (current != null) return current;
      rethrow;
    }
  }

  Future<void> register({
    required String nama,
    required String nik,
    required String noTelp,
    required String alamat,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _apiClient.post(
      '/register',
      body: {
        'nama': nama,
        'nik': nik,
        'no_telp': noTelp,
        'alamat': alamat,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      requiresAuth: false,
    );
  }

  Future<Nasabah> fetchMe() async {
    final json = await _apiClient.get('/me');
    final nasabah = Nasabah.fromJson(json);
    Session.setNasabah(nasabah);
    return nasabah;
  }

  Future<Nasabah> updateProfile({
    required String nama,
    required String noTelp,
    required String alamat,
  }) async {
    final json = await _apiClient.put(
      '/me',
      body: {'nama': nama, 'no_telp': noTelp, 'alamat': alamat},
    );
    final nasabah = Nasabah.fromJson(json);
    Session.setNasabah(nasabah);
    return nasabah;
  }

  Future<void> changePassword({
    required String passwordLama,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _apiClient.put(
      '/me/password',
      body: {
        'password_lama': passwordLama,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
  }

  Future<void> logout() async {
    try {
      await _apiClient.post('/logout');
    } catch (_) {
      // Abaikan galat server saat logout.
    } finally {
      await clearLocalSession();
    }
  }

  Future<void> clearLocalSession() async {
    NotifikasiRepository.instance.clear();
    await Session.clear(tokenStorage: _tokenStorage);
  }
}
