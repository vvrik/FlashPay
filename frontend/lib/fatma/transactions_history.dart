import 'package:flutter/material.dart';
import 'package:signup_task/mohammed/HttpHandle.dart';
import 'package:signup_task/mohammed/Mapper.dart';

import '../nourhan/models/User.dart';
import '../nourhan/models/Transaction.dart';

const blue = Color(0xFF2864E8);
const pale = Color(0xFFE8EFFF);
const bg = Color(0xFFF4F7FD);
const navy = Color(0xFF172746);
const muted = Color(0xFF78869F);
const green = Color(0xFF16865A);
const red = Color(0xFFE15B68);

class TransactionsHistory extends StatelessWidget {
  TransactionsHistory(this._user, {super.key});

  User? _user;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Transaction History',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        fontFamily: 'Georgia',
      ),
      home: HistoryPage(_user),
    );
  }
}

class HistoryPage extends StatefulWidget {
  const HistoryPage(this._user, {super.key});

  final User? _user;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<Transaction> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await HttpHandle.newBuilder()
          .requester()
          .apiOf('api/wallet/transactions')
          .mappingOf(Mapper.GET)
          .send();

      if (!mounted) return;

      if (!res.isSuccess) {
        setState(() => _error = res.errorMessage);
        return;
      }

      final list = res.json?['result'];
      if (list is! List) {
        setState(() => _error = 'Unexpected response from the server.');
        return;
      }

      final txs = list
          .whereType<Map<String, dynamic>>()
          .map(Transaction.fromJson)
          .whereType<Transaction>()
          .toList();
      setState(() => _items = txs);
    } catch (e) {
      debugPrint('API error: $e');
      if (mounted) {
        setState(() => _error = 'Cannot reach the server. Check your connection.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  DataColumn _col(String label) => DataColumn(
    label: Text(
      label,
      style: const TextStyle(
        color: navy,
        fontWeight: FontWeight.bold,
        fontSize: 12,
      ),
    ),
  );


  Widget _tableBody() {
    if (_loading && _items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: red, fontSize: 13),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: Text(
            'No transactions yet.',
            style: TextStyle(color: muted, fontSize: 13),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(pale),
        dataRowMinHeight: 62,
        dataRowMaxHeight: 68,
        columnSpacing: 20,
        horizontalMargin: 16,
        columns: [
          _col('Type'),
          _col('Amount'),
          _col('From / To'),
          _col('Date'),
        ],
        rows: _items.map((t) {
          return DataRow(
            cells: [
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      t.incoming
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded,
                      size: 17,
                      color: t.incoming ? green : red,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      t.type,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              DataCell(
                Text(
                  t.amount,
                  style: TextStyle(
                    color: t.incoming ? green : navy,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              DataCell(
                Text(
                  t.name,
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
              ),
              DataCell(
                Text(
                  t.date,
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     appBar: AppBar(
      backgroundColor: bg,
      title: const Text('History', style: TextStyle(color: navy, fontWeight: FontWeight.w800)),
      centerTitle: false,
      actions: [
        IconButton(
          tooltip: 'Transaction history',
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Transaction history is not part of this task.')),
          ),
          icon: const Icon(Icons.receipt_long_outlined, color: navy),
        ),
        const SizedBox(width: 8),
      ],
    ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
            children: [

              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2864E8), Color(0xFF1746B5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: blue.withOpacity(0.22),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 55,
                      width: 55,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: const Icon(
                        Icons.receipt_long_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Transaction History',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'View and track all your transactions',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),


              Row(
                children: [
                  Expanded(
                    child: summary(
                      Icons.swap_horiz_rounded,
                      'Transactions',
                      '${_items.length}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: summary(
                      Icons.history_rounded,
                      'Activity',
                      'Recent',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),


              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'All Transactions',
                          style: TextStyle(
                            color: navy,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'A detailed record of your account activity',
                          style: TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh',
                    onPressed: _loading ? null : _load,
                    icon: const Icon(Icons.refresh_rounded, color: blue),
                  ),
                ],
              ),

              const SizedBox(height: 18),


              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE5EAF3)),
                  boxShadow: [
                    BoxShadow(
                      color: navy.withOpacity(0.04),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: SizedBox(width: double.infinity, child: _tableBody()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget summary(
      IconData icon,
      String label,
      String value,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 19,
        horizontal: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EAF3)),
        boxShadow: [
          BoxShadow(
            color: navy.withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: blue, size: 25),
          const SizedBox(height: 9),
          Text(
            label,
            style: const TextStyle(
              color: muted,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: navy,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}