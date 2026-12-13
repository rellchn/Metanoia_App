import 'api_client.dart';

class QrService {
  final ApiClient _apiClient;

  QrService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient.instance;

  static final QrService instance = QrService();

  Future<Map<String, dynamic>> scanQr(String token) async {
    return _apiClient.post('/qr/scan', body: {'token': token});
  }
}
