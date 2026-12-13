import 'package:material_ui/material_ui.dart';

import '../../models/notifikasi_item.dart';
import '../../repositories/notifikasi_repository.dart';
import '../../services/api_client.dart';
import '../../utils/formatters.dart';
import 'nota_transaksi_screen.dart';
import 'pengajuan_penarikan_detail_screen.dart';

class PesanMasukScreen extends StatefulWidget {
  const PesanMasukScreen({super.key});

  @override
  State<PesanMasukScreen> createState() => _PesanMasukScreenState();
}

class _PesanMasukScreenState extends State<PesanMasukScreen> {
  static const Color teal = Color(0xFF5B8E8B);
  static const Color background = Color(0xFFEEEEEE);

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      await NotifikasiRepository.instance.refresh();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memuat pesan masuk.')),
      );
    }
  }

  Future<void> _openDetail(NotifikasiItem item) async {
    await NotifikasiRepository.instance.tandaiDibaca(item);
    if (!mounted) return;

    if (item.jenis == NotifikasiJenis.penarikan && item.penarikan != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              PengajuanPenarikanDetailScreen(penarikan: item.penarikan),
        ),
      );
      return;
    }

    if (item.jenis == NotifikasiJenis.setoran && item.setoran != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => NotaTransaksiScreen(
            notaId: item.setoran!.effectiveNotaId,
            initialSetoran: item.setoran,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = NotifikasiRepository.instance;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: teal,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Pesan Masuk',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ValueListenableBuilder<bool>(
        valueListenable: repo.isLoading,
        builder: (context, loading, _) {
          return ValueListenableBuilder<List<NotifikasiItem>>(
            valueListenable: repo.daftar,
            builder: (context, notifications, child) {
              if (loading && notifications.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(color: teal),
                );
              }

              if (notifications.isEmpty) {
                return RefreshIndicator(
                  color: teal,
                  onRefresh: _refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 180),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.mark_email_read_outlined,
                              size: 55,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Belum ada pesan masuk',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                color: teal,
                onRefresh: _refresh,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(14),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final notification = notifications[index];
                    final waktuText = notification.waktu != null
                        ? AppFormatters.jamMenit(notification.waktu!)
                        : '-';
                    final tanggalText = notification.waktu != null
                        ? AppFormatters.tanggalSlash(notification.waktu!)
                        : '-';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: InkWell(
                        onTap: () => _openDetail(notification),
                        borderRadius: BorderRadius.circular(9),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: const BoxDecoration(
                                  color: teal,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.notifications_none,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            notification.judul,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          waktuText,
                                          style: const TextStyle(
                                            fontSize: 9,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      notification.pesan,
                                      style: const TextStyle(
                                        fontSize: 9,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      tanggalText,
                                      style: const TextStyle(
                                        fontSize: 8,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 5),
                              if (!notification.sudahDibaca)
                                const Icon(
                                  Icons.circle,
                                  color: Colors.redAccent,
                                  size: 9,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
