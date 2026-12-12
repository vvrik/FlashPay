import 'package:flutter/material.dart';
import 'package:signup_task/manar_met/register.dart';
import 'package:signup_task/mohammed/HttpHandle.dart';
import 'package:signup_task/mohammed/Mapper.dart';
import 'package:signup_task/nardeen/home_screen.dart';
import 'package:signup_task/nourhan/Validator.dart';
import '../mohammed/Helper.dart';

import '../nourhan/models/User.dart';

class LoginPage extends StatefulWidget {
  LoginPage(this._user, {super.key});

  User? _user;

  @override
  State<LoginPage> createState() => _LoginPageState(_user);
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _identityController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _loading = false;

  _LoginPageState(this._user);

  User? _user;

  @override
  void dispose() {
    _identityController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final res = await HttpHandle.newBuilder()
          .requester().apiOf("api/auth/login")
          .mappingOf(Mapper.POST)
          .json(
        {
          "emailOrPhone": _identityController.text.trim(),
          "password": _passwordController.text,
        }
      ).send();
      if(!mounted) return;
      if(!res.isSuccess) {
        _showMessage(res.errorMessage);
        debugPrint(res.body);
        return;
      }
      final token = res.json?['token'] as String?;
      final user = User.parse(res.json?['viewer'] as Map<String, dynamic>?);
      if(token == null || user == null) {
        _showMessage("Unexpected response from the server");

        return;
      }
      Session.token = token;
      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (context) => HomeScreen(user)), (route) => false);
    } catch (e) {
      debugPrint("API Error: $e");
      if(mounted) {
        _showMessage("Cannot reach the server. Check your connection.");
        _showMessage("$e");
      }
    } finally {
      if(mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        body: Container(
          color: Colors.white,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 14),
                        Center(
                          child: Container(
                            width: 82,
                            height: 82,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(27),
                              color: const Color(0xFF2563EB),
                              boxShadow: [
                                BoxShadow(color: const Color(0xFF2563EB).withOpacity(.34), blurRadius: 35, spreadRadius: 1),
                              ],
                            ),
                            child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 54),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Center(
                          child: Text(
                            'Flash Pay',
                            textDirection: TextDirection.ltr,
                            style: TextStyle(fontSize: 31, fontWeight: FontWeight.w800, letterSpacing: -1.1, color: Color(0xFF172033)),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Center(
                          child: Text(
                            'All your transactions, in one touch',
                            style: TextStyle(fontSize: 14, color: Color(0xFFA6A0B8)),
                          ),
                        ),
                        const SizedBox(height: 38),
                        const Text('Welcome back 👋', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: Color(0xFF172033))),
                        const SizedBox(height: 7),
                        const Text('Log in to your account to continue', style: TextStyle(fontSize: 14, color: Color(0xFF172033))),
                        const SizedBox(height: 28),
                        const _FieldLabel('Email or phone number'),
                        const SizedBox(height: 9),
                        TextFormField(
                          controller: _identityController,
                          keyboardType: TextInputType.emailAddress,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.left,
                          style: const TextStyle(color: Colors.black, fontSize: 14),
                          decoration: _inputDecoration(
                            hint: 'name@example.com',
                            icon: Icons.person_outline_rounded,
                          ),
                          //nourhan gmail section
                          validator: ((v) { // validate with a simple way, this situation accept only numbers and @gmail.com.
                            const gmailExpr = "@gmail.com";
                            if(v == null || v.isEmpty) { // check if the email is empty or null.
                              return "This field is required.";
                            } else { //PHASE 2
                              if(v.endsWith(gmailExpr)) {
                                final ignored = containsAny(v, " ~!#%^&*(){}<>_[]-=\$\\/+");
                                if(ignored != null) {
                                  return "$ignored is not allowed here.";
                                }
                              } else {
                                if(int.tryParse(v) == null) {
                                  return "This number is not valid.";
                                }
                              }
                            }
                            return null; //everyting good
                          }),
                        ),
                        const SizedBox(height: 20),
                        const _FieldLabel('Password'),
                        const SizedBox(height: 9),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          style: const TextStyle(color: Colors.black, fontSize: 14),
                          decoration: _inputDecoration(
                            hint: 'Enter your password',
                            icon: Icons.lock_outline_rounded,
                            suffix: IconButton(
                              tooltip: _obscurePassword ? 'Show your password' : 'Hide your password',
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: const Color(0xFF9189A8), size: 20),
                            ),
                          ),
                          // nourhan password section
                          // v param is the password, check if is null or empty to send a message otherwise send null mean valid.
                          validator: ((v) => ( (v == null || v.isEmpty) ? "This field is required." : null )),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            SizedBox(
                              width: 22,
                              height: 22,
                              child: Checkbox(
                                value: _rememberMe,
                                onChanged: (value) => setState(() => _rememberMe = value ?? false),
                                activeColor: const Color(0xFF2563EB),
                                side: const BorderSide(color: Color(0xFF5D566D)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                              ),
                            ),
                            const SizedBox(width: 7),
                            const Text('Remember me', style: TextStyle(color: Color(0xFFB6B0C5), fontSize: 12)),
                            const Spacer(),
                            TextButton(
                              onPressed: () => {},
                              style: TextButton.styleFrom(foregroundColor: const Color(0xFF2563EB), padding: EdgeInsets.zero),
                              child: const Text('Forget password?', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 54,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFF9A6BFF), Color(0xFF7041E5)]),
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: [BoxShadow(color: const Color(0xFF2563EB).withOpacity(.25), blurRadius: 20, offset: const Offset(0, 8))],
                            ),
                            child: ElevatedButton(
                              onPressed: _loading ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('Log in', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                                  SizedBox(width: 9),
                                  Icon(Icons.arrow_back_rounded, color: Colors.white, size: 19),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 25),
                        Row(
                          children: [
                            const Expanded(child: Divider(color: Color(0xFF292432))),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              child: Text('Additional', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                            ),
                            const Expanded(child: Divider(color: Color(0xFF292432))),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const SizedBox(height: 24),
                        Center(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text('Don\'t have an account? ', style: TextStyle(color: Color(0xFFA6A0B8), fontSize: 13)),
                              TextButton(
                                onPressed: () => _registerPage(),
                                style: TextButton.styleFrom(foregroundColor: const Color(0xFF2563EB), padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                                child: const Text('Create Account', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.shield_outlined, size: 14, color: Color(0xFF777086)),
                              SizedBox(width: 6),
                              Text('By Wraithen Team', style: TextStyle(fontSize: 11, color: Color(0xFF777086))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint, required IconData icon, Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF777186), fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF9189A8), size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 17),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF302A3B)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEA6576)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEA6576)),
      ),
    );
  }

  void _registerPage() {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => SignupPage(null)));
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(fontSize: 13, color: Color(0xFF172033), fontWeight: FontWeight.w700),
      );
}
