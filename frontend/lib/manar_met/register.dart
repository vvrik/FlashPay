
import 'package:flutter/material.dart';
import 'package:signup_task/mai/login.dart';
import 'package:signup_task/mohammed/HttpHandle.dart';

import '../mohammed/Mapper.dart';
import '../mohammed/Helper.dart';
import '../nourhan/models/User.dart';

class SignupPage extends StatefulWidget {
  SignupPage(this._user, {super.key});

  User? _user;

  @override
  State<SignupPage> createState() => _SignupPageState(_user);
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _hidePassword = true;
  bool _loading = false;

  _SignupPageState(this._user);

  User? _user;

  @override
  void dispose() {
    _emailController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final res = await HttpHandle.newBuilder()
          .requester()
          .apiOf('api/auth/register')
          .mappingOf(Mapper.POST)
          .json({
        'firstName': _firstNameController.text.trim(),
        'lastName': _lastNameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'password': _passwordController.text,
      }).send();

      if (!mounted) return;

      if (res.isSuccess) {
        _showMessage('Account created. Please log in.');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoginPage(_user)),
        );
      } else {
        _showMessage(res.errorMessage);
      }
    } catch (e) {
      debugPrint("API Error: $e");
      if (mounted) _showMessage('Cannot reach the server. Check your connection.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  void _loginPage() {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage(_user)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF172554).withValues(alpha: 0.08),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F0FF),
                          borderRadius: BorderRadius.circular(19),
                        ),
                        child: const Icon(
                          Icons.person_add_alt_1_rounded,
                          color: Color(0xFF2563EB),
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Create Account',
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF172033),
                        ),
                      ),
                      const SizedBox(height: 7),
                      const Text(
                        'Fill in your details to get started.',
                        style: TextStyle(fontSize: 14, color: Color(0xFF718096)),
                      ),
                      const SizedBox(height: 27),
                      _fieldLabel('Email Address'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          hintText: 'name@example.com',
                          prefixIcon: Icon(Icons.mail_outline_rounded),
                        ),
                        //nourhan gmail section
                        validator: ((v) { // validate with a simple way, this situation accept only numbers and @gmail.com.
                          const gmailExpr = "@gmail.com";
                          if(v == null || v.isEmpty) { // check if the email is empty or null.
                            return "This field is required.";
                          } else { //PHASE 2
                            if(v.endsWith(gmailExpr)) {
                              final ignored = containsAny(v, " ~!#%^&*(){}<>_-=\$\\/+");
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
                        })
                      ),
                      const SizedBox(height: 17),
                      _fieldLabel('First Name'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _firstNameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          hintText: 'Enter your first name',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        //nourhan section first name
                        //check if the name has any numbers.
                        validator: (v) {
                          if(v == null || v.isEmpty) {
                            return "This field is required.";
                          } else {
                            final ignored = containsAny(v, "0123456789!~@#\$%^&*()_-=+*/\\<>{}[]");
                            if(ignored != null) {
                              return "$ignored not allowed here.";
                            }
                          }
                          return null;
                        }
                      ),
                      const SizedBox(height: 17),
                      _fieldLabel('Last Name'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _lastNameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          hintText: 'Enter your last name',
                          prefixIcon: Icon(Icons.people_outline_rounded),
                        ),
                          //nourhan section last name
                          //check if the name has any numbers.
                          validator: (v) {
                            if(v == null || v.isEmpty) {
                              return "This field is required.";
                            } else {
                              final ignored = containsAny(v, "0123456789!~@#\$%^&*()_-=+*/\\<>{}[]");
                              if(ignored != null) {
                                return "$ignored not allowed here.";
                              }
                            }
                            return null;
                          }
                      ),
                      const SizedBox(height: 17),
                      _fieldLabel('Mobile Number'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          hintText: 'Enter your mobile number',
                          prefixIcon: Icon(Icons.phone_iphone_rounded),
                        ),
                        //nourhan section mobile number.
                        //check if the text is parsable or not.
                        validator: (v) {
                          if(v == null || v.isEmpty) {
                            return "This field is required.";
                          } else {
                            if(int.tryParse(v) == null) {
                              return "This value is not valid.";
                            }
                          }
                          return null;
                        }
                      ),
                      const SizedBox(height: 17),
                      _fieldLabel('Password'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _hidePassword,
                        decoration: InputDecoration(
                          hintText: 'Create a password',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            tooltip: _hidePassword ? 'Show password' : 'Hide password',
                            onPressed: () => setState(() => _hidePassword = !_hidePassword),
                            icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                          ),
                        ),
                          //nourhan section password.
                          //check if the password length is greater than or equal 6.
                        validator: (v) {
                          if(v == null || v.isEmpty) {
                            return "This field is required.";
                          } else {
                            if(v.length < 6) {
                              return "Password must be greater than or equal 6.";
                            }
                          }
                          return null;
                        }
                      ),
                      const SizedBox(height: 25),
                      SizedBox(
                        height: 54,
                        child: FilledButton(
                          onPressed: _createAccount,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                          child: const Text('Create Account'),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Flexible(
                            child: Text(
                              'Already have an account? ',
                              style: TextStyle(color: Color(0xFF718096), fontSize: 13),
                            ),
                          ),
                          TextButton(
                            onPressed: _loginPage,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Log In',
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF344054),
        fontWeight: FontWeight.w700,
        fontSize: 13,
      ),
    );
  }
}