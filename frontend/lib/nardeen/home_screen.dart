
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:signup_task/fatma/transactions_history.dart';
import 'package:signup_task/manar_moh/settings.dart';
import 'package:signup_task/mohammed/Helper.dart';
import 'package:signup_task/nagat/money_transfer.dart';
import 'package:signup_task/nourhan/models/User.dart';

import '../mohammed/HttpHandle.dart';
import '../mohammed/Mapper.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen(this._user, {super.key});
  final User? _user;

  @override
  State<StatefulWidget> createState() => _HomeScreenState(_user);
  
}

class _HomeScreenState extends State<HomeScreen> {
  _HomeScreenState(this.user);
  User? user;

  bool _loading = false;

  static const primary = Color(0xFF168FD0);
  static const dark = Color(0xFF183D58);
  static const muted = Color(0xFF7891A5);

  String get unusedChecks => "test unused checks";

  Future<void> _reload() async {
    if(_loading) return;
    setState(() => _loading = true);
    try {
      final res = await HttpHandle.newBuilder()
          .requester()
          .apiOf("api/me")
          .mappingOf(Mapper.GET).send();
      if(!mounted) return;
      if(res.isSuccess) {
        setState(() {
          user = User.parse(res.json?['viewer'] as Map<String, dynamic>);
        });
      } else {
        _showMessage(context, res.errorMessage);
      }
    } catch(e) {
      debugPrint("Home screen err: $e");
      if(mounted) _showMessage(context, "Cannot reach the server, Check your connection.");
    } finally {
      if(mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _reload,
          child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),

                  _buildWelcome(),
                  const SizedBox(height: 24),

                  _buildWalletCard(),
                  const SizedBox(height: 28),

                  const Text(
                    'Overview',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                  const SizedBox(height: 14),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns =
                      constraints.maxWidth > 500 ? 2 : 2;

                      return GridView.count(
                        crossAxisCount: columns,
                        shrinkWrap: true,
                        physics:
                        const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio:
                        constraints.maxWidth > 500 ? 2.1 : 1.45,
                        children: [
                          _statCard(
                            icon: Icons.swap_horiz_rounded,
                            title: 'Total Transactions',
                            value: "${user!.totalTransactions}",
                            color: primary,
                          ),
                          _statCard(
                            icon: Icons.description_outlined,
                            title: 'Total Cheques',
                            value: "${user!.totalCheques}",
                            color: primary,
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                  const SizedBox(height: 14),

                  _actionButton(
                    icon: Icons.send_rounded,
                    title: 'Money Transfers',
                    subtitle: 'Send and receive money',
                    onTap: () {

                      Navigator.push(context, MaterialPageRoute(builder: (context) => const MoneyTransferPage()));
                    },
                  ),

                  const SizedBox(height: 12),

                  _actionButton(
                    icon: Icons.receipt_long_rounded,
                    title: 'Cheques',
                    subtitle: 'Manage your cheques',
                    onTap: () {
                      _showMessage(context, 'My Cheques');
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const ChequePage()));
                    },
                  ),

                  const SizedBox(height: 12),

                  _actionButton(
                    icon: Icons.history_rounded,
                    title: 'Transaction History',
                    subtitle: 'View all your transactions',
                    onTap: () {

                      Navigator.push(context, MaterialPageRoute(builder: (context) => TransactionsHistory(user)));
                    },
                  ),

                  const SizedBox(height: 12),

                  _actionButton(
                    icon: Icons.settings_accessibility_rounded,
                    title: 'Settings',
                    subtitle: 'Customize your settings',
                    onTap: () {

                      Navigator.push(context, MaterialPageRoute(builder: (context) => AccountSettingsPage(user)));
                    },
                  ),

                  const SizedBox(height: 35),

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
        ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            color: const Color(0xFFE2F3FF),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.account_balance_wallet_rounded,
            color: primary,
            size: 25,
          ),
        ),
        const SizedBox(width: 12),

        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FlashPay',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),
            Text(
              'Home',
              style: TextStyle(fontSize: 12, color: muted),
            ),
          ],
        ),

        const Spacer(),

        Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFE2F3FF),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.person_outline_rounded,
            color: primary,
          ),
        ),
      ],
    );
  }

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Welcome back',
          style: TextStyle(
            fontSize: 15,
            color: muted,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '${user?.fullName}',
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          "Your wallet",
          style: TextStyle(
            fontSize: 13,
            color: muted,
          ),
        ),
      ],
    );
  }

  Widget _buildWalletCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF168FD0),
            Color(0xFF55B8EB),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.20),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Available Balance',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white,
                size: 27,
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            'EGP ${user!.balance}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 29,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),

          const SizedBox(height: 22),

          Container(
            height: 1,
            color: Colors.white30,
          ),

          const SizedBox(height: 14),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Wallet Account',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              Text(
                '••••',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFEDF3F8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: muted,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 17,
            vertical: 16,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: const Color(0xFFEDF3F8),
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: primary,
                  size: 24,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.chevron_right_rounded,
                color: primary,
                size: 25,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMessage(BuildContext context, String page) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$page - Coming soon'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: primary,
      ),
    );
  }
}
