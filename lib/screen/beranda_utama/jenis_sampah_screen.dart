import 'package:material_ui/material_ui.dart';

import '../../models/jenis_sampah.dart';
import '../../repositories/katalog_repository.dart';
import '../../services/api_client.dart';
import '../../utils/formatters.dart';

class JenisSampahScreen extends StatefulWidget {
  const JenisSampahScreen({super.key});

  @override
  State<JenisSampahScreen> createState() => _JenisSampahScreenState();
}

class _JenisSampahScreenState extends State<JenisSampahScreen> {
  static const Color teal = Color(0xFF5B8E8B);
  static const Color background = Color(0xFFEEEEEE);
  static const Color yellow = Color(0xFFFFE45C);

  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) tampilkanPeringatanHarga();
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
        _errorMessage = 'Gagal memuat data jenis sampah.';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memuat data jenis sampah.')),
      );
    }
  }

  void tampilkanPeringatanHarga() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.fromLTRB(15, 18, 15, 8),
          content: SizedBox(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 55),
                const SizedBox(height: 8),
                const Text(
                  'Informasi Harga Sampah',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Harga yang ditampilkan berlaku untuk sampah '
                  'yang telah dipilah berdasarkan jenisnya. Sampah '
                  'campuran dapat memiliki nilai setoran lebih rendah.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(12, 5, 12, 12),
          actions: [
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF299B58),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                child: const Text(
                  'Oke, Mengerti',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget kategoriHeader(String nama) {
    return Container(
      width: double.infinity,
      height: 27,
      margin: const EdgeInsets.only(bottom: 10),
      alignment: Alignment.center,
      color: teal,
      child: Text(
        nama,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget kartuSampah(JenisSampah item) {
    final hargaText = item.hargaSudahDipilah != null
        ? AppFormatters.rupiah(item.hargaSudahDipilah!)
        : 'Belum tersedia';

    return Container(
      height: 82,
      decoration: BoxDecoration(
        color: const Color(0xFFBED6D5),
        border: Border.all(color: const Color(0xFF477D7A), width: 0.8),
        borderRadius: BorderRadius.circular(7),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 2,
            offset: const Offset(1, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Container(
            width: 66,
            height: 72,
            margin: const EdgeInsets.only(left: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5),
            ),
            clipBehavior: Clip.antiAlias,
            child: item.gambarUrl != null
                ? Image.network(
                    item.gambarUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.recycling, size: 34, color: teal);
                    },
                  )
                : const Icon(Icons.recycling, size: 34, color: teal),
          ),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 3, 4, 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.kode,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF173C3B),
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          item.nama,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.deskripsi,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 8,
                            height: 1.1,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  height: 16,
                  width: double.infinity,
                  alignment: Alignment.center,
                  color: yellow,
                  child: Text(
                    hargaText,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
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

  Widget daftarKartu(List<JenisSampah> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 2.0,
      ),
      itemBuilder: (context, index) {
        return kartuSampah(items[index]);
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
        toolbarHeight: 78,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Jenis Sampah',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
      ),
      body: ValueListenableBuilder<bool>(
        valueListenable: repo.isLoading,
        builder: (context, loading, _) {
          return ValueListenableBuilder<List<JenisSampah>>(
            valueListenable: repo.items,
            builder: (context, _, _) {
              final daftarKategori = repo.groupedByKategori();

              if (loading && daftarKategori.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(color: teal),
                );
              }

              if (daftarKategori.isEmpty) {
                return RefreshIndicator(
                  color: teal,
                  onRefresh: () => _loadData(forceRefresh: true),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 180),
                      Center(
                        child: Text(
                          _errorMessage ?? 'Belum ada data jenis sampah.',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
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
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(14, 18, 14, 25),
                  itemCount: daftarKategori.length,
                  itemBuilder: (context, index) {
                    final kategori = daftarKategori[index];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          kategoriHeader(kategori.nama),
                          daftarKartu(kategori.items),
                        ],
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
