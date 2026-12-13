import 'package:flutter/foundation.dart';

import '../models/jenis_sampah.dart';
import '../services/api_client.dart';

class KatalogKategoriGroup {
  final String nama;
  final List<JenisSampah> items;

  const KatalogKategoriGroup({required this.nama, required this.items});
}

class KatalogRepository {
  static const List<String> urutanKategori = [
    'Plastik',
    'Kertas',
    'Logam',
    'Kaca',
    'Lainnya',
  ];

  final ApiClient _apiClient;

  KatalogRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient.instance;

  static final KatalogRepository instance = KatalogRepository();

  final ValueNotifier<List<JenisSampah>> items =
      ValueNotifier<List<JenisSampah>>([]);
  final ValueNotifier<bool> isLoading = ValueNotifier<bool>(false);

  bool _hasLoaded = false;

  Future<List<JenisSampah>> load({bool forceRefresh = false}) async {
    if (_hasLoaded && !forceRefresh) {
      return items.value;
    }

    isLoading.value = true;
    try {
      final json = await _apiClient.get('/jenis-sampah');
      final rawList = json['data'];
      final parsed = rawList is List
          ? rawList
                .whereType<Map<String, dynamic>>()
                .map(JenisSampah.fromJson)
                .toList()
          : <JenisSampah>[];

      items.value = parsed;
      _hasLoaded = true;
      return parsed;
    } finally {
      isLoading.value = false;
    }
  }

  List<JenisSampah> byKategori(String kategori) {
    final target = kategori.trim().toLowerCase();
    return items.value
        .where((item) => item.kategori.trim().toLowerCase() == target)
        .toList();
  }

  List<KatalogKategoriGroup> groupedByKategori() {
    final grouped = <String, List<JenisSampah>>{};
    final displayNames = <String, String>{};

    for (final item in items.value) {
      final rawName = item.kategori.trim().isEmpty
          ? 'Lainnya'
          : item.kategori.trim();
      final key = rawName.toLowerCase();
      grouped.putIfAbsent(key, () => <JenisSampah>[]).add(item);
      displayNames.putIfAbsent(key, () => rawName);
    }

    final result = <KatalogKategoriGroup>[];
    final visited = <String>{};

    for (final nama in urutanKategori) {
      final key = nama.toLowerCase();
      final list = grouped[key];
      if (list != null && list.isNotEmpty) {
        result.add(KatalogKategoriGroup(nama: nama, items: list));
        visited.add(key);
      }
    }

    for (final entry in grouped.entries) {
      if (!visited.contains(entry.key) && entry.value.isNotEmpty) {
        result.add(
          KatalogKategoriGroup(
            nama: displayNames[entry.key] ?? entry.key,
            items: entry.value,
          ),
        );
      }
    }

    return result;
  }
}
