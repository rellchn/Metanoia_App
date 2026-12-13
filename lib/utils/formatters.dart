import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static bool _localeInitialized = false;

  static Future<void> ensureLocaleInitialized() async {
    if (_localeInitialized) return;
    await initializeDateFormatting('id_ID');
    _localeInitialized = true;
  }

  static String rupiah(num nominal) {
    final isNegative = nominal < 0;
    final absRounded = nominal.abs().round();
    final formatted = NumberFormat('#,##0', 'id_ID').format(absRounded);
    return isNegative ? '-Rp $formatted' : 'Rp $formatted';
  }

  static String tanggalLengkap(DateTime date) {
    return DateFormat('EEEE, d MMM yyyy', 'id_ID').format(date.toLocal());
  }

  static String tanggalBulanTahun(DateTime date) {
    return DateFormat('d MMMM yyyy', 'id_ID').format(date.toLocal());
  }

  static String tanggalSlash(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'id_ID').format(date.toLocal());
  }

  static String jamMenit(DateTime date) {
    return DateFormat('HH:mm', 'id_ID').format(date.toLocal());
  }

  static String beratKg(num berat) {
    if (berat == berat.roundToDouble()) {
      return '${berat.toInt()} Kg';
    }
    final formatted = NumberFormat('#,##0.##', 'id_ID').format(berat);
    return '$formatted Kg';
  }
}
