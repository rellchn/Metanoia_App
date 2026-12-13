import 'penarikan.dart';
import 'setoran.dart';

enum NotifikasiJenis { penarikan, setoran }

class NotifikasiItem {
  final String key;
  final NotifikasiJenis jenis;
  final String judul;
  final String pesan;
  final DateTime? waktu;
  final Penarikan? penarikan;
  final Setoran? setoran;
  final bool sudahDibaca;

  const NotifikasiItem({
    required this.key,
    required this.jenis,
    required this.judul,
    required this.pesan,
    required this.waktu,
    this.penarikan,
    this.setoran,
    this.sudahDibaca = false,
  });

  NotifikasiItem copyWith({bool? sudahDibaca}) {
    return NotifikasiItem(
      key: key,
      jenis: jenis,
      judul: judul,
      pesan: pesan,
      waktu: waktu,
      penarikan: penarikan,
      setoran: setoran,
      sudahDibaca: sudahDibaca ?? this.sudahDibaca,
    );
  }
}
