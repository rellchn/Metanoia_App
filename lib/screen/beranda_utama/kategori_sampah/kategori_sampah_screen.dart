import 'package:material_ui/material_ui.dart';

import '../../../models/jenis_sampah.dart';
import '../../../repositories/katalog_repository.dart';
import '../../../services/api_client.dart';
import '../../../utils/formatters.dart';

class KategoriSampahScreen extends StatefulWidget {
  final String namaKategori;

  const KategoriSampahScreen({super.key, required this.namaKategori});

  @override
  State<KategoriSampahScreen> createState() => _KategoriSampahScreenState();
}

class _KategoriSampahScreenState extends State<KategoriSampahScreen> {
  static const Color teal = Color(0xFF5B8E8B);
  static const Color background = Color(0xFFEEEEEE);
  static const Color yellow = Color(0xFFF5D77C);

  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _tampilkanPeringatan();
    });
  }

  Future<void> _loadData({bool forceRefresh = false}) async {
    setState(() {
      _errorMessage = null;
    });

    try {
      await KatalogRepository.instance.load(forceRefresh: forceRefresh);
      if (mounted) setState(() {});
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.displayMessage;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat data kategori ${widget.namaKategori}.';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat data kategori ${widget.namaKategori}.'),
        ),
      );
    }
  }

  void _tampilkanPeringatan() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: const Row(
            children: [
              Icon(Icons.info_outline, color: teal, size: 25),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Informasi Harga Sampah',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: const Text(
            'Harga yang ditampilkan berlaku untuk sampah '
            'yang telah dipilah berdasarkan jenisnya. '
            'Sampah campuran dapat memiliki nilai setoran '
            'lebih rendah.',
            style: TextStyle(fontSize: 14, height: 1.5, color: Colors.black87),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: teal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Oke, Mengerti'),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = KatalogRepository.instance;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: teal,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Kategori ${widget.namaKategori}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: ValueListenableBuilder<bool>(
        valueListenable: repo.isLoading,
        builder: (context, loading, _) {
          return ValueListenableBuilder<List<JenisSampah>>(
            valueListenable: repo.items,
            builder: (context, _, _) {
              final items = repo.byKategori(widget.namaKategori);

              if (loading && items.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(color: teal),
                );
              }

              if (items.isEmpty) {
                return RefreshIndicator(
                  color: teal,
                  onRefresh: () => _loadData(forceRefresh: true),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 160),
                      Center(
                        child: Text(
                          _errorMessage ??
                              'Belum ada jenis sampah ${widget.namaKategori}.',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                color: teal,
                onRefresh: () => _loadData(forceRefresh: true),
                child: GridView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
                  itemCount: items.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 2.5,
                  ),
                  itemBuilder: (context, index) {
                    return _KartuJenisSampah(
                      item: items[index],
                      teal: teal,
                      yellow: yellow,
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

class _KartuJenisSampah extends StatelessWidget {
  final JenisSampah item;
  final Color teal;
  final Color yellow;

  const _KartuJenisSampah({
    required this.item,
    required this.teal,
    required this.yellow,
  });

  @override
  Widget build(BuildContext context) {
    final hargaText = item.hargaSudahDipilah != null
        ? AppFormatters.rupiah(item.hargaSudahDipilah!)
        : 'Belum tersedia';
    final detailText = item.deskripsi.isNotEmpty
        ? '${item.nama} - ${item.deskripsi}'
        : item.nama;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: const Color(0xFFBDBDBD)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: item.gambarUrl != null
                  ? Image.network(
                      item.gambarUrl!,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.recycling,
                          color: Color(0xFF9DB8B7),
                          size: 35,
                        );
                      },
                    )
                  : const Icon(
                      Icons.recycling,
                      color: Color(0xFF9DB8B7),
                      size: 35,
                    ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(2, 3, 2, 0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.kode,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: teal,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          detailText,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 8,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  color: yellow,
                  padding: const EdgeInsets.symmetric(
                    vertical: 3,
                    horizontal: 2,
                  ),
                  child: Text(
                    hargaText,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 7,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
