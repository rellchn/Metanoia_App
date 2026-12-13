class Nasabah {
  final int id;
  final String nama;
  final String noTelp;
  final int saldo;
  final String status;
  final String nik;
  final String alamat;
  final DateTime? tanggalDaftar;
  final bool bolehTarik;
  final DateTime? tanggalBolehTarik;

  const Nasabah({
    required this.id,
    required this.nama,
    required this.noTelp,
    required this.saldo,
    required this.status,
    this.nik = '',
    this.alamat = '',
    this.tanggalDaftar,
    this.bolehTarik = true,
    this.tanggalBolehTarik,
  });

  factory Nasabah.fromJson(Map<String, dynamic> rawJson) {
    final json = rawJson['data'] is Map<String, dynamic>
        ? rawJson['data'] as Map<String, dynamic>
        : rawJson;

    return Nasabah(
      id: _parseInt(json['id']),
      nama: (json['nama'] ?? '').toString(),
      noTelp: (json['no_telp'] ?? '').toString(),
      saldo: _parseInt(json['saldo']),
      status: (json['status'] ?? '').toString(),
      nik: (json['nik'] ?? '').toString(),
      alamat: (json['alamat'] ?? '').toString(),
      tanggalDaftar: _parseDate(json['tanggal_daftar']),
      bolehTarik: _parseBool(json['boleh_tarik'], defaultValue: true),
      tanggalBolehTarik: _parseDate(json['tanggal_boleh_tarik']),
    );
  }

  Nasabah copyWith({
    int? id,
    String? nama,
    String? noTelp,
    int? saldo,
    String? status,
    String? nik,
    String? alamat,
    DateTime? tanggalDaftar,
    bool? bolehTarik,
    DateTime? tanggalBolehTarik,
  }) {
    return Nasabah(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      noTelp: noTelp ?? this.noTelp,
      saldo: saldo ?? this.saldo,
      status: status ?? this.status,
      nik: nik ?? this.nik,
      alamat: alamat ?? this.alamat,
      tanggalDaftar: tanggalDaftar ?? this.tanggalDaftar,
      bolehTarik: bolehTarik ?? this.bolehTarik,
      tanggalBolehTarik: tanggalBolehTarik ?? this.tanggalBolehTarik,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) {
      final parsedDouble = double.tryParse(value.trim());
      if (parsedDouble != null) return parsedDouble.round();
    }
    return 0;
  }

  static bool _parseBool(dynamic value, {required bool defaultValue}) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.trim().toLowerCase();
      if (lower == 'true' || lower == '1') return true;
      if (lower == 'false' || lower == '0') return false;
    }
    return defaultValue;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    return DateTime.tryParse(text);
  }
}
