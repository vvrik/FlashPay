
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:signup_task/mohammed/HttpHandle.dart';
import 'package:signup_task/mohammed/Mapper.dart';

class RedeemChequePage extends StatefulWidget {
  const RedeemChequePage({super.key});

  @override
  State<RedeemChequePage> createState() => _RedeemChequePageState();
}

class _RedeemChequePageState extends State<RedeemChequePage> {
  static const primary = Color(0xFF168FD0);
  static const dark = Color(0xFF183D58);
  static const muted = Color(0xFF7891A5);

  final TextEditingController _keyController =
  TextEditingController();

  bool _loading = false;
  bool _success = false;

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _pasteCheque() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);

    if (!mounted) return;

    if (data?.text == null || data!.text!.trim().isEmpty) {
      _showMessage('Clipboard is empty.');
      return;
    }

    setState(() {
      _keyController.text = data.text!.trim();
      _success = false;
    });
  }

  Future<void> _redeemCheque() async {
    if (_loading) return;

    final key = _keyController.text.trim();

    // nourhan validation section - cheque code
    // check if the cheque code is empty :>
    if (key.isEmpty) {
      _showMessage('Please enter a cheque code.');
      return;
    }

    setState(() {
      _loading = true;
      _success = false;
    });

    try {
      final response = await HttpHandle.newBuilder()
          .requester()
          .apiOf('api/wallet/redeem')
          .mappingOf(Mapper.POST)
          .json({
        'key': key,
      })
          .send();

      if (!mounted) return;

      if (response.isSuccess) {
        setState(() {
          _success = true;
          _keyController.clear();
        });

        _showMessage(
          response.json?['message']?.toString() ??
              'Cheque redeemed successfully!',
        );
      } else {
        _showMessage(response.errorMessage);
      }
    } catch (e) {
      debugPrint('Cheque redemption error: $e');

      if (mounted) {
        _showMessage(
          'Cannot reach the server. Check your connection.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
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
          'Redeem Cheque',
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

              _buildChequeField(),

              const SizedBox(height: 24),

              _buildConfirmButton(),

              if (_success) ...[
                const SizedBox(height: 25),
                _buildSuccessCard(),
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
            Icons.qr_code_scanner_rounded,
            color: primary,
            size: 30,
          ),
        ),

        const SizedBox(height: 22),

        const Text(
          'Redeem a cheque',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),

        const SizedBox(height: 7),

        const Text(
          'Enter the cheque code to receive your money.',
          style: TextStyle(
            fontSize: 14,
            color: muted,
          ),
        ),
      ],
    );
  }

  Widget _buildChequeField() {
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
            'Cheque Code',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: dark,
            ),
          ),

          const SizedBox(height: 17),

          TextField(
            controller: _keyController,
            enabled: !_loading,
            onChanged: (_) {
              if (_success) {
                setState(() => _success = false);
              }
            },
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _redeemCheque(),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: dark,
            ),
            decoration: InputDecoration(
              hintText: 'Paste your cheque code here',
              hintStyle: const TextStyle(
                color: Colors.black38,
                fontSize: 13,
              ),
              filled: true,
              fillColor: const Color(0xFFF2F7FC),
              suffixIcon: IconButton(
                onPressed: _loading ? null : _pasteCheque,
                tooltip: 'Paste',
                icon: const Icon(
                  Icons.content_paste_rounded,
                  color: primary,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(
                  color: Color(0xFFEDF3F8),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(
                  color: primary,
                  width: 1.5,
                ),
              ),
            ),
          ),

          const SizedBox(height: 13),

          const Row(
            children: [
              Icon(
                Icons.info_outline,
                color: muted,
                size: 15,
              ),
              SizedBox(width: 6),
              Text(
                'Make sure the cheque code is correct.',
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

  Widget _buildConfirmButton() {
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
          onPressed: _loading ? null : _redeemCheque,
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
                Icons.verified_rounded,
                color: Colors.white,
              ),
              SizedBox(width: 10),
              Text(
                'Confirm Redemption',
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

  Widget _buildSuccessCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F8EE),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFB9EBD2),
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF18A879),
            size: 48,
          ),

          SizedBox(height: 12),

          Text(
            'Cheque Redeemed!',
            style: TextStyle(
              color: Color(0xFF157A56),
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),

          SizedBox(height: 6),

          Text(
            'The cheque has been successfully redeemed.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF43876B),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
