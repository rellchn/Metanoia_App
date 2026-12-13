import 'package:material_ui/material_ui.dart';

import '../../models/setoran.dart';
import '../../services/api_client.dart';
import '../../services/riwayat_service.dart';
import '../../utils/formatters.dart';

class NotaTransaksiScreen extends StatefulWidget {
  final int notaId;
  final Setoran? initialSetoran;

  const NotaTransaksiScreen({
    super.key,
    required this.notaId,
    this.initialSetoran,
  });

  @override
  State<NotaTransaksiScreen> createState() => _NotaTransaksiScreenState();
}

class _NotaTransaksiScreenState extends State<NotaTransaksiScreen> {
  static const Color teal = Color(0xFF5B8E8B);

  NotaTransaksi? _nota;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadNota();
  }

  Future<void> _loadNota() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final nota = await RiwayatService.instance.fetchNota(widget.notaId);
      if (!mounted) return;
      setState(() {
        _nota = nota;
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
        _errorMessage = 'Gagal memuat nota transaksi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final nota = _nota;
    final fallback = widget.initialSetoran;

    final tanggal = nota?.tanggal ?? fallback?.tanggal;
    final items = nota?.items ?? fallback?.items ?? const <SetoranItem>[];
    final totalNilai = nota?.totalNilai ?? fallback?.totalNilai ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFC6C6C6),
      appBar: AppBar(
        backgroundColor: teal,
        foregroundColor: Colors.white,
        title: const Text(
          'Nota Transaksi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading && fallback == null
          ? const Center(child: CircularProgressIndicator(color: teal))
          : nota == null && fallback == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _errorMessage ?? 'Nota transaksi tidak tersedia.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black87),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _loadNota,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: teal,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 430),
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Divider(color: Colors.black, thickness: 1),
                      const SizedBox(height: 4),
                      const Text(
                        'BSSE',
                        style: TextStyle(
                          color: teal,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          height: 1,
                        ),
                      ),
                      const Text(
                        'Bank Sampah Saung Egang',
                        style: TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        color: teal,
                        padding: const EdgeInsets.all(6),
                        child: const Text(
                          'Jl. Cikondang No. 48 Sadang Serang, Bandung',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white, fontSize: 9),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        tanggal != null
                            ? AppFormatters.tanggalLengkap(tanggal)
                            : '-',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Divider(color: Colors.black),
                      const Row(
                        children: [
                          SizedBox(
                            width: 22,
                            child: Text(
                              'No',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: Text(
                              'Item',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Berat (Kg)',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              'Price (Rp)',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.black),
                      ...items.asMap().entries.map((entry) {
                        final index = entry.key;
                        final item = entry.value;

                        return Container(
                          color: index.isEven
                              ? const Color(0xFFE5F2F8)
                              : Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 22,
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(fontSize: 9),
                                ),
                              ),
                              Expanded(
                                flex: 4,
                                child: Text(
                                  '${item.labelItem} (${AppFormatters.rupiah(item.hargaPerKg)}/kg)',
                                  style: const TextStyle(fontSize: 9),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  AppFormatters.beratKg(item.berat),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 9),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  AppFormatters.rupiah(item.bagianNasabah),
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(fontSize: 9),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const Divider(color: Colors.black, thickness: 1),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'TOTAL',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            AppFormatters.rupiah(totalNilai),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Note:',
                        style: TextStyle(
                          fontSize: 9,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 30),
                      const Center(
                        child: Text(
                          'RECEIPT',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
