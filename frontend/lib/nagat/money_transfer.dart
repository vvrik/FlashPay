import 'package:flutter/material.dart';
import 'package:signup_task/aya/cheques_fallback.dart';
import 'package:signup_task/mohammed/HttpHandle.dart';
import 'package:signup_task/mohammed/Mapper.dart';

import '../hassan/cheque_create_page.dart';
import '../youssef/cheque_use_page.dart';


const navy = Color(0xFF142B4A);
const blue = Color(0xFF2864E8);
const paleBlue = Color(0xFFEAF1FF);
const background = Color(0xFFF6F8FC);

class MoneyTransferPage extends StatefulWidget {
  const MoneyTransferPage({super.key});

  @override
  State<MoneyTransferPage> createState() => _MoneyTransferPageState();
}

class _MoneyTransferPageState extends State<MoneyTransferPage> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _recipient = TextEditingController();
  bool _loading = false;
  @override
  void dispose() {
    _amount.dispose();
    _recipient.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _confirm() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.tryParse(_amount.text.trim());
    if(amount == null) {
      _showMessage("Enter a valid amount.");
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await HttpHandle()
          .requester().apiOf("api/wallet/transfer")
          .mappingOf(Mapper.POST).json(
          {
            "emailOrPhone": _recipient.text.trim(),
            "amount": _amount.text,
          }
      ).send();
      if(!mounted) return;
      if(res.isSuccess) {
        _showMessage("Transfer successful");
        _recipient.clear();
        _amount.clear();
      } else {
        _showMessage(res.errorMessage);
      }
    } catch (e) {
      debugPrint("Transfer failed: $e");
      if(mounted) _showMessage("Cannot reach the server, Check your connection.");
    } finally {
      if(mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: background,
        title: const Text('Flash Pay', style: TextStyle(color: navy, fontWeight: FontWeight.w800)),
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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2864E8), Color(0xFF173B91)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 34),
                  SizedBox(height: 20),
                  Text('Simple. Fast. Secure.', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  SizedBox(height: 5),
                  Text('Send money', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                  SizedBox(height: 6),
                  Text('Enter the transaction details below.', style: TextStyle(color: Colors.white, height: 1.4)),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text('Financial transactions', style: TextStyle(color: navy, fontSize: 21, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text('Fill in the details to continue', style: TextStyle(color: Color(0xFF7C8798), fontSize: 14)),
            const SizedBox(height: 20),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Amount (EGP)', style: TextStyle(fontWeight: FontWeight.w700, color: navy)),
                  const SizedBox(height: 9),
                  TextFormField(
                    controller: _amount,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      hintText: 'e.g. 250',
                      prefixIcon: Icon(Icons.payments_outlined),
                      suffixText: 'EGP',
                    ),
                    //nourhan section balance.
                    //check if the amount below 5 egp or greater than 60,000 egp
                    validator: (v) {
                      if(v == null || v.isEmpty) {
                        return "This field is required.";
                      } else {
                        final balance = double.tryParse(v);
                        if(balance == null) {
                          return "Please enter a valid number.";
                        }
                        if((balance < 5) || (balance > 60000)) {
                          return "Value must be at least 5 and less than 60,000";
                        }
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  const Text('Recipient details', style: TextStyle(fontWeight: FontWeight.w700, color: navy)),
                  const SizedBox(height: 9),
                  TextFormField(
                    controller: _recipient,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'Phone number or email',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    //nourhan section email or phone.
                    //check if the text is null.
                    validator: (v) {
                      if(v == null || v.isEmpty) {
                        return "This field is required.";
                      }
                      ///We don't need to check for the email or phone.
                      ///The server will check for it and then give a response.
                      return null;
                    },
                  ),
                  const SizedBox(height: 23),
                  SizedBox(
                    height: 56,
                    child: FilledButton(
                      onPressed: _loading ? null : _confirm,
                      style: FilledButton.styleFrom(
                        backgroundColor: blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Confirm transaction', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded, size: 19),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChequePage())),
              icon: const Icon(Icons.receipt_long_outlined),
              label: const Text('Go to Cheque options'),
              style: OutlinedButton.styleFrom(
                foregroundColor: blue,
                side: const BorderSide(color: Color(0xFFCAD8F7)),
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'Demo interface only — no real payment is processed.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF8791A1), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class ChequePage extends StatelessWidget {
  const ChequePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: background,
        title: const Text('Check options', style: TextStyle(color: navy, fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: paleBlue,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: const Center(
                  child: Icon(Icons.receipt_long_rounded, size: 86, color: blue),
                ),
              ),
              const SizedBox(height: 28),
              const Text('Choose an option', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: navy)),
              const SizedBox(height: 8),
              const Text('What would you like to do with your check?', style: TextStyle(color: Color(0xFF7C8798), height: 1.4)),
              const SizedBox(height: 26),
              _ChequeOption(
                icon: Icons.fact_check_outlined,
                title: 'Use a cheque',
                subtitle: 'Continue with an existing cheque',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RedeemChequePage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 15),
              _ChequeOption(
                icon: Icons.add_circle_outline_rounded,
                title: 'Create a new cheque',
                subtitle: 'Start creating a new cheque',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CreateChequePage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 15),
              _ChequeOption(
                icon: Icons.remove_circle_outline_rounded,
                title: 'Delete cheque',
                subtitle: 'Delete an existing cheque',
                onTap: () {
                  _showMessage(context, 'Delete cheque selected');
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const ChequeFallbackPage()));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$message — demo only'), behavior: SnackBarBehavior.floating),
    );
  }
}

class _ChequeOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ChequeOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE1E7F0)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: paleBlue, borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: blue, size: 27),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: navy)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(subtitle, style: const TextStyle(color: Color(0xFF7C8798))),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: blue),
        onTap: onTap,
      ),
    );
  }
}
