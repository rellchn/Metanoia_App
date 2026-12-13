import '../models/setoran.dart';
import 'api_client.dart';

class SetoranPage {
  final List<Setoran> items;
  final int currentPage;
  final int lastPage;

  const SetoranPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
  });

  bool get hasMore => currentPage < lastPage;
}

class RiwayatService {
  final ApiClient _apiClient;

  RiwayatService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient.instance;

  static final RiwayatService instance = RiwayatService();

  Future<SetoranPage> fetchRiwayatSetoran({int page = 1}) async {
    final json = await _apiClient.get(
      '/riwayat-setoran',
      queryParameters: {'page': '$page'},
    );

    final rawList = json['data'];
    final items = rawList is List
        ? rawList
              .whereType<Map<String, dynamic>>()
              .map(Setoran.fromJson)
              .toList()
        : <Setoran>[];

    final meta = json['meta'];
    final currentPage = meta is Map<String, dynamic>
        ? _parseInt(meta['current_page'], fallback: page)
        : page;
    final lastPage = meta is Map<String, dynamic>
        ? _parseInt(meta['last_page'], fallback: currentPage)
        : currentPage;

    return SetoranPage(
      items: items,
      currentPage: currentPage,
      lastPage: lastPage,
    );
  }

  Future<NotaTransaksi> fetchNota(int id) async {
    final json = await _apiClient.get('/nota/$id');
    return NotaTransaksi.fromJson(json);
  }

  static int _parseInt(dynamic value, {required int fallback}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }
}
