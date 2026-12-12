

class ChequeRow {
  final String code, amount, status, date;

  const ChequeRow(this.code, this.amount, this.status, this.date);

  bool get valid => status == 'VALID';

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  static String _two(int n) => n.toString().padLeft(2, '0');


  static String _formatDate(String iso) {
    final d = DateTime.parse(iso).toLocal();
    return '${_two(d.day)} ${_months[d.month - 1]} ${d.year}, ${_two(d.hour)}:${_two(d.minute)}';
  }


  static ChequeRow? fromJson(Map<String, dynamic> j) {
    try {
      return ChequeRow(
        j['chequeKey'] as String,
        j['value'].toString(),
        j['status'] as String,
        _formatDate(j['createdAt'] as String),
      );
    } catch (e) {
      return null;
    }
  }
}