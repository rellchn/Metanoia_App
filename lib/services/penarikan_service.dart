import '../models/penarikan.dart';
import 'api_client.dart';

class PenarikanPage {
  final List<Penarikan> items;
  final int currentPage;
  final int lastPage;

  const PenarikanPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
  });

  bool get hasMore => currentPage < lastPage;
}

class PenarikanService {
  final ApiClient _apiClient;

  PenarikanService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient.instance;

  static final PenarikanService instance = PenarikanService();

  Future<PenarikanPage> fetchPenarikan({int page = 1}) async {
    final json = await _apiClient.get(
      '/penarikan',
      queryParameters: {'page': '$page'},
    );

    final rawList = json['data'];
    final items = rawList is List
        ? rawList
              .whereType<Map<String, dynamic>>()
              .map(Penarikan.fromJson)
              .toList()
        : <Penarikan>[];

    final meta = json['meta'];
    final currentPage = meta is Map<String, dynamic>
        ? _parseInt(meta['current_page'], fallback: page)
        : page;
    final lastPage = meta is Map<String, dynamic>
        ? _parseInt(meta['last_page'], fallback: currentPage)
        : currentPage;

    return PenarikanPage(
      items: items,
      currentPage: currentPage,
      lastPage: lastPage,
    );
  }

  Future<Penarikan> fetchDetail(int id) async {
    final json = await _apiClient.get('/penarikan/$id');
    return Penarikan.fromJson(json);
  }

  Future<Penarikan> ajukanPenarikan({
    required int nominal,
    String catatan = '',
  }) async {
    final body = <String, dynamic>{'nominal': nominal};
    if (catatan.trim().isNotEmpty) {
      body['catatan'] = catatan.trim();
    }

    final json = await _apiClient.post('/penarikan', body: body);
    return Penarikan.fromJson(json);
  }

  static int _parseInt(dynamic value, {required int fallback}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }
}
