
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;

import 'package:signup_task/mohammed/HttpHandle.dart';
import 'package:signup_task/mohammed/Mapper.dart';

class CreateChequePage extends StatefulWidget {
  const CreateChequePage({super.key});

  @override
  State<CreateChequePage> createState() => _CreateChequePageState();
}

class _CreateChequePageState extends State<CreateChequePage> {
  static const primary = Color(0xFF168FD0);
  static const dark = Color(0xFF183D58);
  static const muted = Color(0xFF7891A5);

  final TextEditingController _amountController =
  TextEditingController();

  bool _loading = false;
  String? _chequeKey;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _createCheque() async {
    if (_loading) return;

    final amount = _amountController.text.trim();

    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(amount)) {
      _showMessage('Enter a valid amount (up to 2 decimal places).');
      return;
    }
    // nourhan validation section - balance
    // check if the balance is below 5 or greather than 60,000
    final bal = double.parse(amount);
    if ((bal < 5) || (bal > 60000)) {
      _showMessage('Value must be at least 5 and less than 60,000');
      return;
    }

    setState(() {
      _loading = true;
      _chequeKey = null;
    });

    try {
      final response = await HttpHandle.newBuilder()
          .requester()
          .apiOf('api/wallet/cheque')
          .mappingOf(Mapper.POST)
          .json({
        'amount': amount,
      })
          .send();

      if (!mounted) return;

      if (response.isSuccess) {
        final key = response.json?['key']?.toString();

        if (key == null || key.isEmpty) {
          _showMessage('Cheque created, but no cheque key was returned.');
          return;
        }

        setState(() {
          _chequeKey = key;
        });

        _showMessage('Cheque created successfully!');
      } else {
        _showMessage(response.errorMessage);
      }
    } catch (e) {
      debugPrint('Cheque creation error: $e');

      if (mounted) {
        _showMessage('Cannot reach the server. Check your connection.');
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _copyCheque() async {
    if (_chequeKey == null) return;

    await Clipboard.setData(
      ClipboardData(text: _chequeKey!),
    );

    if (mounted) {
      _showMessage('Cheque code copied successfully!');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: dark,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF2F6FC),
        elevation: 0,
        foregroundColor: dark,
        title: const Text(
          'Create Cheque',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 18,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),

              const SizedBox(height: 30),

              _buildAmountField(),

              const SizedBox(height: 24),

              _buildGenerateButton(),

              if (_chequeKey != null) ...[
                const SizedBox(height: 30),
                _buildChequeResult(),
              ],

              const SizedBox(height: 40),

              Center(
                child: Text(
                  'FlashPay by Wraithen Team',
                  style: TextStyle(
                    color: Colors.blueGrey.shade300,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 58,
          width: 58,
          decoration: BoxDecoration(
            color: const Color(0xFFE2F3FF),
            borderRadius: BorderRadius.circular(17),
          ),
          child: const Icon(
            Icons.receipt_long_rounded,
            color: primary,
            size: 30,
          ),
        ),

        const SizedBox(height: 22),

        const Text(
          'Create a new cheque',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),

        const SizedBox(height: 7),

        const Text(
          'Enter the amount you want to issue.',
          style: TextStyle(
            fontSize: 14,
            color: muted,
          ),
        ),
      ],
    );
  }

  Widget _buildAmountField() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFEDF3F8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Cheque Amount',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: dark,
            ),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              const Text(
                'EGP',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: TextField(
                  controller: _amountController,
                  enabled: !_loading,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                  decoration: const InputDecoration(
                    hintText: '0.00',
                    hintStyle: TextStyle(color: Colors.black26),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),

          const Divider(color: Color(0xFFE5EDF5)),

          const Text(
            'Enter the cheque value in EGP.',
            style: TextStyle(
              fontSize: 12,
              color: muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenerateButton() {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              primary,
              Color(0xFF55B8EB),
            ],
          ),
          borderRadius: BorderRadius.circular(17),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(0.20),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: _loading ? null : _createCheque,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(17),
            ),
          ),
          child: _loading
              ? const SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2.5,
            ),
          )
              : const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_circle_outline_rounded,
                color: Colors.white,
              ),
              SizedBox(width: 10),
              Text(
                'Generate Cheque',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChequeResult() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFEDF3F8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Your Cheque Code',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F8EE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Generated',
                  style: TextStyle(
                    color: Color(0xFF18A879),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Material(
            color: const Color(0xFFEAF5FC),
            borderRadius: BorderRadius.circular(13),
            child: InkWell(
              onTap: _copyCheque,
              borderRadius: BorderRadius.circular(13),
              child: Padding(
                padding: const EdgeInsets.all(17),
                child: Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        _chequeKey!,
                        style: const TextStyle(
                          color: dark,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),

                    const Icon(
                      Icons.copy_rounded,
                      color: primary,
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          const Row(
            children: [
              Icon(
                Icons.info_outline,
                color: muted,
                size: 15,
              ),
              SizedBox(width: 6),
              Text(
                'Tap the code to copy it.',
                style: TextStyle(
                  fontSize: 12,
                  color: muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
