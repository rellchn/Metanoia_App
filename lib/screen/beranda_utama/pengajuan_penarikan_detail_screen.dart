import 'package:material_ui/material_ui.dart';

import '../../models/penarikan.dart';
import '../../services/api_client.dart';
import '../../services/penarikan_service.dart';
import '../../utils/formatters.dart';

class PengajuanPenarikanDetailScreen extends StatefulWidget {
  final Penarikan? penarikan;
  final int? penarikanId;

  const PengajuanPenarikanDetailScreen({
    super.key,
    this.penarikan,
    this.penarikanId,
  });

  @override
  State<PengajuanPenarikanDetailScreen> createState() =>
      _PengajuanPenarikanDetailScreenState();
}

class _PengajuanPenarikanDetailScreenState
    extends State<PengajuanPenarikanDetailScreen> {
  static const Color teal = Color(0xFF5B8E8B);
  static const Color background = Color(0xFFEEEEEE);

  Penarikan? _penarikan;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _penarikan = widget.penarikan;
    final id = widget.penarikanId ?? widget.penarikan?.id;
    if (id != null && id > 0) {
      _loadDetail(id);
    }
  }

  Future<void> _loadDetail(int id) async {
    if (_penarikan == null) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final detail = await PenarikanService.instance.fetchDetail(id);
      if (!mounted) return;
      setState(() {
        _penarikan = detail;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (_penarikan == null) {
          _errorMessage = e.displayMessage;
        }
      });
      if (_penarikan != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.displayMessage)));
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (_penarikan == null) {
          _errorMessage = 'Gagal memuat detail pengajuan penarikan.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final penarikan = _penarikan;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: teal,
        foregroundColor: Colors.white,
        title: const Text(
          'Pengajuan Penarikan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading && penarikan == null
          ? const Center(child: CircularProgressIndicator(color: teal))
          : penarikan == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _errorMessage ?? 'Data pengajuan penarikan tidak tersedia.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),
              ),
            )
          : _buildContent(penarikan),
    );
  }

  Widget _buildContent(Penarikan penarikan) {
    final status = penarikan.effectiveStatus;
    final waktuBanner = penarikan.tanggalNotifikasi != null
        ? AppFormatters.jamMenit(penarikan.tanggalNotifikasi!)
        : '-';
    final tanggalPengajuanText = penarikan.tanggalPengajuan != null
        ? '${AppFormatters.tanggalBulanTahun(penarikan.tanggalPengajuan!)}\n'
              '${AppFormatters.jamMenit(penarikan.tanggalPengajuan!)}'
        : '-';
    final metodeText = penarikan.metodePencairan.trim().isNotEmpty
        ? penarikan.metodePencairan.trim()
        : 'Tunai di BSSE';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFC8E6C9),
              borderRadius: BorderRadius.circular(12),
            ),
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
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pengajuan Penarikan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(waktuBanner, style: const TextStyle(fontSize: 10)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _headlineForStatus(status),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFD6D6D6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Detail Pengajuan',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 16),
                _detailRow('Tanggal Pengajuan', tanggalPengajuanText),
                const SizedBox(height: 18),
                _detailRow(
                  'Nominal Penarikan',
                  AppFormatters.rupiah(penarikan.nominal),
                  valueColor: teal,
                  bold: true,
                ),
                const SizedBox(height: 18),
                _detailRow('Metode Pencairan', metodeText),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Expanded(
                      child: Text('Status', style: TextStyle(fontSize: 12)),
                    ),
                    _buildStatusBadge(status),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _headlineForStatus(StatusPenarikan status) {
    switch (status) {
      case StatusPenarikan.menunggu:
        return 'Pengajuan Penarikan Saldo Berhasil Dikirim';
      case StatusPenarikan.disetujui:
        return 'Pengajuan Penarikan Saldo Disetujui';
      case StatusPenarikan.ditolak:
        return 'Pengajuan Penarikan Saldo Ditolak';
    }
  }

  static Widget _buildStatusBadge(StatusPenarikan status) {
    late final Color bgColor;
    late final Color fgColor;
    late final IconData icon;
    late final String label;

    switch (status) {
      case StatusPenarikan.menunggu:
        bgColor = const Color(0xFFFFD89B);
        fgColor = const Color(0xFFB7791F);
        icon = Icons.access_time;
        label = 'Menunggu\nPersetujuan';
        break;
      case StatusPenarikan.disetujui:
        bgColor = const Color(0xFFC8E6C9);
        fgColor = const Color(0xFF2E7D32);
        icon = Icons.check_circle_outline;
        label = 'Disetujui';
        break;
      case StatusPenarikan.ditolak:
        bgColor = const Color(0xFFFFCDD2);
        fgColor = const Color(0xFFC62828);
        icon = Icons.cancel_outlined;
        label = 'Ditolak';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: fgColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: fgColor,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _detailRow(
    String label,
    String value, {
    Color valueColor = Colors.black87,
    bool bold = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12,
              color: valueColor,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}
