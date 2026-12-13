enum StatusPenarikan { menunggu, disetujui, ditolak }

class Penarikan {
  final int id;
  final int nominal;
  final String statusRaw;
  final String catatan;
  final String catatanPengajuan;
  final String metodePencairan;
  final DateTime? tanggalPengajuan;
  final DateTime? tanggalKeputusan;
  final DateTime? tanggalDiserahkan;

  const Penarikan({
    required this.id,
    required this.nominal,
    required this.statusRaw,
    this.catatan = '',
    this.catatanPengajuan = '',
    this.metodePencairan = '',
    this.tanggalPengajuan,
    this.tanggalKeputusan,
    this.tanggalDiserahkan,
  });

  StatusPenarikan get effectiveStatus {
    final normalized = statusRaw.trim().toLowerCase();
    if (normalized == 'disetujui') {
      return StatusPenarikan.disetujui;
    }
    if (normalized == 'ditolak') {
      return StatusPenarikan.ditolak;
    }
    return StatusPenarikan.menunggu;
  }

  String get statusKey {
    switch (effectiveStatus) {
      case StatusPenarikan.menunggu:
        return 'menunggu';
      case StatusPenarikan.disetujui:
        return 'disetujui';
      case StatusPenarikan.ditolak:
        return 'ditolak';
    }
  }

  DateTime? get tanggalNotifikasi {
    switch (effectiveStatus) {
      case StatusPenarikan.disetujui:
      case StatusPenarikan.ditolak:
        return tanggalKeputusan ?? tanggalPengajuan;
      case StatusPenarikan.menunggu:
        return tanggalPengajuan;
    }
  }

  factory Penarikan.fromJson(Map<String, dynamic> rawJson) {
    final json = rawJson['data'] is Map<String, dynamic>
        ? rawJson['data'] as Map<String, dynamic>
        : rawJson;

    return Penarikan(
      id: _parseInt(json['id']),
      nominal: _parseInt(json['nominal']),
      statusRaw: (json['status'] ?? 'menunggu').toString(),
      catatan: (json['catatan'] ?? '').toString(),
      catatanPengajuan: (json['catatan_pengajuan'] ?? '').toString(),
      metodePencairan: (json['metode_pencairan'] ?? '').toString(),
      tanggalPengajuan: _parseDate(json['tanggal_pengajuan']),
      tanggalKeputusan: _parseDate(json['tanggal_keputusan']),
      tanggalDiserahkan: _parseDate(json['tanggal_diserahkan']),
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

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    return DateTime.tryParse(text);
  }
}
