import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/notifikasi_item.dart';
import '../models/penarikan.dart';
import '../models/setoran.dart';
import '../services/penarikan_service.dart';
import '../services/riwayat_service.dart';
import '../services/session_manager.dart';
import '../utils/formatters.dart';

class NotifikasiRepository {
  final PenarikanService _penarikanService;
  final RiwayatService _riwayatService;

  NotifikasiRepository({
    PenarikanService? penarikanService,
    RiwayatService? riwayatService,
  }) : _penarikanService = penarikanService ?? PenarikanService.instance,
       _riwayatService = riwayatService ?? RiwayatService.instance;

  static final NotifikasiRepository instance = NotifikasiRepository();

  final ValueNotifier<List<NotifikasiItem>> daftar =
      ValueNotifier<List<NotifikasiItem>>([]);
  final ValueNotifier<bool> isLoading = ValueNotifier<bool>(false);
  final ValueNotifier<String?> errorMessage = ValueNotifier<String?>(null);

  int get jumlahBelumDibaca =>
      daftar.value.where((item) => !item.sudahDibaca).length;

  static List<NotifikasiItem> deriveNotifications({
    required List<Penarikan> penarikanList,
    required List<Setoran> setoranList,
    Set<String> readKeys = const {},
  }) {
    final items = <NotifikasiItem>[];

    for (final p in penarikanList) {
      final key = 'penarikan_${p.id}_${p.statusKey}';
      final pesan = _pesanPenarikan(p);
      items.add(
        NotifikasiItem(
          key: key,
          jenis: NotifikasiJenis.penarikan,
          judul: 'Pengajuan Penarikan',
          pesan: pesan,
          waktu: p.tanggalNotifikasi,
          penarikan: p,
          sudahDibaca: readKeys.contains(key),
        ),
      );
    }

    for (final s in setoranList) {
      final key = 'setoran_${s.id}_berhasil';
      items.add(
        NotifikasiItem(
          key: key,
          jenis: NotifikasiJenis.setoran,
          judul: 'Setoran Sampah',
          pesan: 'Setoran berhasil sebesar ${AppFormatters.rupiah(s.totalNilai)}.',
          waktu: s.tanggal,
          setoran: s,
          sudahDibaca: readKeys.contains(key),
        ),
      );
    }

    items.sort((a, b) {
      final ta = a.waktu;
      final tb = b.waktu;
      if (ta == null && tb == null) return 0;
      if (ta == null) return 1;
      if (tb == null) return -1;
      return tb.compareTo(ta);
    });

    return items;
  }

  static String _pesanPenarikan(Penarikan p) {
    final nominalText = AppFormatters.rupiah(p.nominal);
    switch (p.effectiveStatus) {
      case StatusPenarikan.menunggu:
        return 'Pengajuan penarikan $nominalText berhasil dikirim.';
      case StatusPenarikan.disetujui:
        return 'Pengajuan penarikan Anda disetujui. Silakan ambil tunai di BSSE pada jam buka.';
      case StatusPenarikan.ditolak:
        final catatan = p.catatan.trim();
        if (catatan.isNotEmpty) {
          return 'Pengajuan penarikan Anda ditolak ($nominalText): $catatan';
        }
        return 'Pengajuan penarikan Anda ditolak ($nominalText).';
    }
  }

  String _prefsKey() {
    final nasabahId = Session.current?.id ?? 0;
    return 'notifikasi_dibaca_$nasabahId';
  }

  Future<Set<String>> _loadReadKeys() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_prefsKey());
      return list == null ? <String>{} : list.toSet();
    } catch (_) {
      return <String>{};
    }
  }

  Future<void> _saveReadKeys(Set<String> keys) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_prefsKey(), keys.toList());
    } catch (_) {
      // Abaikan jika penyimpanan preferensi gagal di lingkungan tes.
    }
  }

  Future<void> refresh() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final results = await Future.wait([
        _penarikanService.fetchPenarikan(page: 1),
        _riwayatService.fetchRiwayatSetoran(page: 1),
        _loadReadKeys(),
      ]);

      final penarikanPage = results[0] as PenarikanPage;
      final setoranPage = results[1] as SetoranPage;
      final readKeys = results[2] as Set<String>;

      daftar.value = deriveNotifications(
        penarikanList: penarikanPage.items,
        setoranList: setoranPage.items,
        readKeys: readKeys,
      );
    } catch (e) {
      errorMessage.value = e.toString();
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> tandaiDibaca(NotifikasiItem item) async {
    if (item.sudahDibaca) return;
    final readKeys = await _loadReadKeys();
    readKeys.add(item.key);
    await _saveReadKeys(readKeys);

    daftar.value = daftar.value
        .map((e) => e.key == item.key ? e.copyWith(sudahDibaca: true) : e)
        .toList();
  }

  void clear() {
    daftar.value = [];
    errorMessage.value = null;
  }
}
