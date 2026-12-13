class JenisSampah {
  final String kode;
  final String nama;
  final String deskripsi;
  final String kategori;
  final String? gambarUrl;
  final int? hargaSudahDipilah;
  final int? hargaBelumDipilah;
  final int? hargaCampuran;

  const JenisSampah({
    required this.kode,
    required this.nama,
    required this.deskripsi,
    required this.kategori,
    this.gambarUrl,
    this.hargaSudahDipilah,
    this.hargaBelumDipilah,
    this.hargaCampuran,
  });

  factory JenisSampah.fromJson(Map<String, dynamic> json) {
    final harga = json['harga'];
    final hargaMap = harga is Map<String, dynamic> ? harga : const {};
    final rawUrl = json['gambar_url']?.toString().trim();

    return JenisSampah(
      kode: (json['kode'] ?? '').toString(),
      nama: (json['nama'] ?? '').toString(),
      deskripsi: (json['deskripsi'] ?? '').toString(),
      kategori: (json['kategori'] ?? '').toString(),
      gambarUrl: (rawUrl == null || rawUrl.isEmpty) ? null : rawUrl,
      hargaSudahDipilah: _parseNullableInt(hargaMap['sudah_dipilah']),
      hargaBelumDipilah: _parseNullableInt(hargaMap['belum_dipilah']),
      hargaCampuran: _parseNullableInt(hargaMap['campuran']),
    );
  }

  static int? _parseNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;
      final parsed = double.tryParse(trimmed);
      if (parsed != null) return parsed.round();
    }
    return null;
  }
}
