import 'package:material_ui/material_ui.dart';

import '../../models/setoran.dart';
import '../../services/api_client.dart';
import '../../services/riwayat_service.dart';
import '../../utils/formatters.dart';
import '../../utils/riwayat_grouping.dart';
import 'app_bottom_navigation.dart';
import 'informasi_screen.dart';
import 'nota_transaksi_screen.dart';
import 'saya_screen.dart';
import 'scan_qr_screen.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  static const Color teal = Color(0xFF5B8E8B);
  static const Color background = Color(0xFFEEEEEE);

  final ScrollController _scrollController = ScrollController();
  final List<Setoran> _setoranList = [];

  bool _isLoading = true;
  bool _isLoadingMore = false;
  int _currentPage = 1;
  bool _hasMore = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadInitial();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _isLoadingMore || !_hasMore) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 150) {
      _loadMore();
    }
  }

  Future<void> _loadInitial() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final page = await RiwayatService.instance.fetchRiwayatSetoran(page: 1);
      if (!mounted) return;
      setState(() {
        _setoranList
          ..clear()
          ..addAll(page.items);
        _currentPage = page.currentPage;
        _hasMore = page.hasMore;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.displayMessage;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memuat riwayat setoran.';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memuat riwayat setoran.')),
      );
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    setState(() {
      _isLoadingMore = true;
    });

    try {
      final nextPage = _currentPage + 1;
      final page = await RiwayatService.instance.fetchRiwayatSetoran(
        page: nextPage,
      );
      if (!mounted) return;
      setState(() {
        _setoranList.addAll(page.items);
        _currentPage = page.currentPage;
        _hasMore = page.hasMore;
        _isLoadingMore = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingMore = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _bukaNotaGroup(RiwayatTanggalGroup group) async {
    if (group.setoranList.isEmpty) return;

    if (group.setoranList.length == 1) {
      final setoran = group.setoranList.first;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => NotaTransaksiScreen(
            notaId: setoran.effectiveNotaId,
            initialSetoran: setoran,
          ),
        ),
      );
      return;
    }

    final chosen = await showDialog<Setoran>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: const Text('Pilih Nota Setoran'),
          children: group.setoranList.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final setoran = entry.value;
            return SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, setoran),
              child: Text(
                'Setoran #$idx - ${AppFormatters.rupiah(setoran.totalNilai)}',
              ),
            );
          }).toList(),
        );
      },
    );

    if (chosen == null || !mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NotaTransaksiScreen(
          notaId: chosen.effectiveNotaId,
          initialSetoran: chosen,
        ),
      ),
    );
  }

  void showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$feature akan segera tersedia.')));
  }

  @override
  Widget build(BuildContext context) {
    final groups = groupSetoranByDate(_setoranList);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: teal,
        foregroundColor: Colors.white,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          'Riwayat Transaksi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading && _setoranList.isEmpty
          ? const Center(child: CircularProgressIndicator(color: teal))
          : groups.isEmpty
          ? RefreshIndicator(
              color: teal,
              onRefresh: _loadInitial,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 180),
                  Center(
                    child: Text(
                      _errorMessage ?? 'Belum ada riwayat setoran.',
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              color: teal,
              onRefresh: _loadInitial,
              child: ListView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(14),
                itemCount: groups.length + (_isLoadingMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index >= groups.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: CircularProgressIndicator(color: teal),
                      ),
                    );
                  }

                  final group = groups[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD0D0D0),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.tanggalLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(8),
                          color: const Color(0xFFF5F5F5),
                          child: Column(
                            children: group.items.map((item) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.labelItem,
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                    ),
                                    Text(
                                      AppFormatters.beratKg(item.berat),
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            const Text(
                              'Total Transaksi : ',
                              style: TextStyle(fontSize: 12),
                            ),
                            Text(
                              AppFormatters.rupiah(group.totalNilai),
                              style: const TextStyle(
                                color: teal,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Align(
                          alignment: Alignment.centerRight,
                          child: SizedBox(
                            height: 30,
                            child: ElevatedButton(
                              onPressed: () => _bukaNotaGroup(group),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: teal,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                              child: const Text(
                                'Detail',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: 1,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pop(context);
              break;
            case 1:
              break;
            case 2:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ScanQrScreen()),
              );
              break;
            case 3:
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const InformasiScreen(),
                ),
              );
              break;
            case 4:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SayaScreen()),
              );
              break;
          }
        },
      ),
    );
  }
}
