enum TransactionsType { IN, OUT }


class Transaction {
  final String type, amount, name, date;
  final TransactionsType txType;

  const Transaction(this.type, this.amount, this.name, this.date, this.txType);

  bool get incoming => txType == TransactionsType.IN;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _formatDate(String iso) {
    final d = DateTime.parse(iso).toLocal();
    return '${_two(d.day)} ${_months[d.month - 1]} ${d.year}, ${_two(d.hour)}:${_two(d.minute)}';
  }


  static String _label(String t) =>
      t.isEmpty ? t : t[0].toUpperCase() + t.substring(1).toLowerCase();



  static Transaction? fromJson(Map<String, dynamic> j) {
    try {
      final incoming = j['direction'] == 'IN';
      final amount = j['amount'].toString();
      return Transaction(
        _label(j['type'] as String),
        '${incoming ? '+' : '-'} $amount EGP',
        (j['counterpartName'] as String?) ?? 'FlexPay',
        _formatDate(j['createdAt'] as String),
        incoming ? TransactionsType.IN : TransactionsType.OUT,
      );
    } catch (e) {
      return null;
    }
  }
}