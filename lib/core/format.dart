import 'package:intl/intl.dart';

/// Format angka & tanggal dalam gaya Indonesia (koma desimal, titik ribuan).
class Fmt {
  static final _kwh = NumberFormat('#,##0.00', 'id_ID');
  static final _num = NumberFormat('#,##0.##', 'id_ID');
  static final _date = DateFormat('d MMM yyyy', 'id_ID');
  static final _dateLong = DateFormat('EEEE, d MMMM yyyy', 'id_ID');
  static final _month = DateFormat('MMMM yyyy', 'id_ID');
  static final _weekday = DateFormat('E', 'id_ID');

  /// 3.6 → "3,60"
  static String kwh(double v) => _kwh.format(v);

  /// 1200 → "1.200", 2.5 → "2,5"
  static String number(double v) => _num.format(v);

  static String date(DateTime d) => _date.format(d);
  static String dateLong(DateTime d) => _dateLong.format(d);
  static String month(DateTime d) => _month.format(d);

  /// "Sen", "Sel", ...
  static String weekdayShort(DateTime d) => _weekday.format(d);

  /// Tanggal untuk kolom `date` di PostgreSQL: "2026-12-02".
  static String isoDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
}
