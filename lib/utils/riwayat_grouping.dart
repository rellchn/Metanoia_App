import '../models/setoran.dart';
import 'formatters.dart';

class RiwayatTanggalGroup {
  final DateTime? tanggal;
  final String tanggalLabel;
  final List<Setoran> setoranList;

  const RiwayatTanggalGroup({
    required this.tanggal,
    required this.tanggalLabel,
    required this.setoranList,
  });

  List<SetoranItem> get items =>
      setoranList.expand((setoran) => setoran.items).toList();

  int get totalNilai =>
      setoranList.fold(0, (sum, setoran) => sum + setoran.totalNilai);
}

List<RiwayatTanggalGroup> groupSetoranByDate(List<Setoran> setoranList) {
  final grouped = <String, List<Setoran>>{};
  final dateByKey = <String, DateTime?>{};

  for (final setoran in setoranList) {
    final localDate = setoran.tanggal?.toLocal();
    final key = localDate == null
        ? 'tanpa_tanggal'
        : '${localDate.year.toString().padLeft(4, '0')}-'
              '${localDate.month.toString().padLeft(2, '0')}-'
              '${localDate.day.toString().padLeft(2, '0')}';

    grouped.putIfAbsent(key, () => <Setoran>[]).add(setoran);
    dateByKey.putIfAbsent(
      key,
      () => localDate == null
          ? null
          : DateTime(localDate.year, localDate.month, localDate.day),
    );
  }

  final entries = grouped.entries.toList()
    ..sort((a, b) {
      final da = dateByKey[a.key];
      final db = dateByKey[b.key];
      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;
      return db.compareTo(da);
    });

  return entries.map((entry) {
    final date = dateByKey[entry.key];
    return RiwayatTanggalGroup(
      tanggal: date,
      tanggalLabel: date == null ? '-' : AppFormatters.tanggalLengkap(date),
      setoranList: entry.value,
    );
  }).toList();
}
