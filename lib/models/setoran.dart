class SetoranItem {
  final String kode;
  final String nama;
  final String kondisi;
  final double berat;
  final int hargaPerKg;
  final int nilai;
  final int bagianNasabah;
  final int bagianBsse;

  const SetoranItem({
    required this.kode,
    required this.nama,
    this.kondisi = '',
    required this.berat,
    required this.hargaPerKg,
    required this.nilai,
    required this.bagianNasabah,
    required this.bagianBsse,
  });

  String get labelItem => kode.isNotEmpty ? '$nama ($kode)' : nama;

  factory SetoranItem.fromJson(Map<String, dynamic> json) {
    return SetoranItem(
      kode: (json['kode'] ?? '').toString(),
      nama: (json['nama'] ?? '').toString(),
      kondisi: (json['kondisi'] ?? '').toString(),
      berat: _parseDouble(json['berat']),
      hargaPerKg: _parseInt(json['harga_per_kg']),
      nilai: _parseInt(json['nilai']),
      bagianNasabah: _parseInt(json['bagian_nasabah']),
      bagianBsse: _parseInt(json['bagian_bsse']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) {
      final parsed = double.tryParse(value.trim());
      if (parsed != null) return parsed.round();
    }
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value.trim()) ?? 0;
    }
    return 0;
  }
}

class Setoran {
  final int id;
  final int notaId;
  final DateTime? tanggal;
  final List<SetoranItem> items;
  final int totalNilai;
  final int nilaiSetoran;
  final int bagianNasabah;
  final int bagianBsse;

  const Setoran({
    required this.id,
    required this.notaId,
    required this.tanggal,
    required this.items,
    required this.totalNilai,
    required this.nilaiSetoran,
    required this.bagianNasabah,
    required this.bagianBsse,
  });

  int get effectiveNotaId => notaId > 0 ? notaId : id;

  factory Setoran.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final parsedItems = rawItems is List
        ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(SetoranItem.fromJson)
              .toList()
        : <SetoranItem>[];

    return Setoran(
      id: SetoranItem._parseInt(json['id']),
      notaId: SetoranItem._parseInt(json['nota_id']),
      tanggal: json['tanggal'] == null
          ? null
          : DateTime.tryParse(json['tanggal'].toString()),
      items: parsedItems,
      totalNilai: SetoranItem._parseInt(json['total_nilai']),
      nilaiSetoran: SetoranItem._parseInt(json['nilai_setoran']),
      bagianNasabah: SetoranItem._parseInt(json['bagian_nasabah']),
      bagianBsse: SetoranItem._parseInt(json['bagian_bsse']),
    );
  }
}

class NotaTransaksi {
  final int id;
  final String nomor;
  final String namaNasabah;
  final DateTime? tanggal;
  final List<SetoranItem> items;
  final int totalNilai;
  final int bagianNasabah;
  final int bagianBsse;

  const NotaTransaksi({
    required this.id,
    required this.nomor,
    required this.namaNasabah,
    required this.tanggal,
    required this.items,
    required this.totalNilai,
    required this.bagianNasabah,
    required this.bagianBsse,
  });

  factory NotaTransaksi.fromJson(Map<String, dynamic> rawJson) {
    final json = rawJson['data'] is Map<String, dynamic>
        ? rawJson['data'] as Map<String, dynamic>
        : rawJson;

    final rawItems = json['items'];
    final parsedItems = rawItems is List
        ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(SetoranItem.fromJson)
              .toList()
        : <SetoranItem>[];

    return NotaTransaksi(
      id: SetoranItem._parseInt(json['id']),
      nomor: (json['nomor'] ?? '').toString(),
      namaNasabah: (json['nama_nasabah'] ?? '').toString(),
      tanggal: json['tanggal'] == null
          ? null
          : DateTime.tryParse(json['tanggal'].toString()),
      items: parsedItems,
      totalNilai: SetoranItem._parseInt(json['total_nilai']),
      bagianNasabah: SetoranItem._parseInt(json['bagian_nasabah']),
      bagianBsse: SetoranItem._parseInt(json['bagian_bsse']),
    );
  }
}
