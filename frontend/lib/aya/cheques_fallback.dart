import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:signup_task/mohammed/HttpHandle.dart';
import 'package:signup_task/mohammed/Mapper.dart';
import '../nourhan/models/Cheque.dart';



class ChequeFallbackPage extends StatefulWidget {
  const ChequeFallbackPage({super.key});

  @override
  State<ChequeFallbackPage> createState() => _ChequeFallbackPageState();
}

class _ChequeFallbackPageState extends State<ChequeFallbackPage> {
  static const Color blue = Color(0xFF1746A2);
  static const Color navy = Color(0xFF172B4D);
  static const Color background = Color(0xFFF7F9FD);
  static const Color border = Color(0xFFE3E8F1);
  static const Color muted = Color(0xFF778399);
  static const Color selected = Color(0xFFEDF3FF);
  static const Color green = Color(0xFF16865A);
  static const Color red = Color(0xFFD92D20);

  List<ChequeRow> _items = [];
  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? selectedKey;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }


  String _msgOf(dynamic res) {
    final j = res.json;
    final m = j?['message'] ?? j?['result'];
    return m?.toString() ?? res.errorMessage;
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await HttpHandle.newBuilder()
          .requester()
          .apiOf('api/wallet/cheques')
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

      final rows = list
          .whereType<Map<String, dynamic>>()
          .map(ChequeRow.fromJson)
          .whereType<ChequeRow>()
          .toList();
      setState(() => _items = rows);
    } catch (e) {
      debugPrint('API error: $e');
      if (mounted) {
        setState(() => _error = 'Cannot reach the server. Check your connection.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _deactivate(ChequeRow c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Deactivate cheque?'),
        content: Text(
          'This cheque will be cancelled and ${c.amount} EGP will be '
              'returned to your balance.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Deactivate', style: TextStyle(color: red)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final res = await HttpHandle.newBuilder()
          .requester()
          .apiOf('api/wallet/deactivate')
          .mappingOf(Mapper.POST)
          .json({'key': c.code})
          .send();

      if (!mounted) return;

      _showMessage(_msgOf(res));

      if (res.isSuccess) {
        selectedKey = null;
        await _load();
      }
    } catch (e) {
      debugPrint('API error: $e');
      if (mounted) _showMessage('Cannot reach the server. Check your connection.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copy(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) _showMessage('Cheque code copied');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 25, 18, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PAYMENTS',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.3,
                          fontWeight: FontWeight.w800,
                          color: blue,
                        ),
                      ),
                      const SizedBox(height: 9),
                      const Text(
                        'Cheques Management',
                        style: TextStyle(
                          fontSize: 25,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                          color: navy,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'View and manage your cheques.',
                        style: TextStyle(fontSize: 13, color: muted),
                      ),
                      const SizedBox(height: 24),
                      _buildTable(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: border)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: blue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.account_balance_wallet_rounded,
              color: Colors.white,
              size: 23,
            ),
          ),
          const SizedBox(width: 11),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Flash Pay',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: navy,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Digital Payments',
                style: TextStyle(fontSize: 11, color: muted),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Refresh',
            onPressed: (_loading || _busy) ? null : _load,
            icon: const Icon(Icons.refresh_rounded, color: blue),
          ),
        ],
      ),
    );
  }

  Widget _buildTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: navy.withOpacity(0.045),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Column(
          children: [
            _buildTableHeader(),
            _buildTableBody(),
          ],
        ),
      ),
    );
  }


  Widget _buildTableBody() {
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
            'No cheques yet.',
            style: TextStyle(color: muted, fontSize: 13),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _items.length,
      itemBuilder: (context, index) => _buildRow(_items[index]),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      height: 55,
      color: blue,
      child: Row(
        children: [
          Expanded(
            child: Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 17),
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(color: Colors.white.withOpacity(0.22)),
                ),
              ),
              child: const Text(
                'Code',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: const Text(
                'Created At',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(ChequeRow c) {
    final isSelected = selectedKey == c.code;

    return Column(
      children: [
        Material(
          color: isSelected ? selected : Colors.white,
          child: InkWell(
            onTap: () {
              setState(() {
                selectedKey = isSelected ? null : c.code;
              });
            },
            child: SizedBox(
              height: 62,
              child: Row(
                children: [

                  Expanded(
                    child: Container(
                      height: double.infinity,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 17),
                      decoration: const BoxDecoration(
                        border: Border(
                          right: BorderSide(color: border),
                          bottom: BorderSide(color: border),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.code,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: navy,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${c.amount} EGP',
                            style: const TextStyle(color: muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),

                  Expanded(
                    child: Container(
                      height: double.infinity,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: border)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            c.date,
                            style: const TextStyle(color: muted, fontSize: 11),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            c.valid ? 'Valid' : 'Not valid',
                            style: TextStyle(
                              color: c.valid ? green : red,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),


        if (isSelected)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: selected,
              border: Border(bottom: BorderSide(color: border)),
            ),
            child: Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _copy(c.code),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copy code'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: blue,
                      side: const BorderSide(color: blue),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),

                  if (c.valid)
                    OutlinedButton.icon(
                      onPressed: _busy ? null : () => _deactivate(c),
                      icon: _busy
                          ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Icon(Icons.block_rounded, size: 18),
                      label: const Text('Deactivate'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: red,
                        side: const BorderSide(color: red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}