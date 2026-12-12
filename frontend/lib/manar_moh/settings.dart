import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:signup_task/mai/login.dart';
import 'package:signup_task/mohammed/HttpHandle.dart';
import 'package:signup_task/mohammed/Mapper.dart';

import '../nourhan/models/User.dart';

class AccountSettingsPage extends StatefulWidget {
  AccountSettingsPage(this._user, {super.key});

  User? _user;

  @override
  State<AccountSettingsPage> createState() =>
      _AccountSettingsPageState(_user);
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  static const blue = Color(0xFF2161E8);
  static const darkBlue = Color(0xFF102D68);
  static const mutedBlue = Color(0xFF61769F);

  _AccountSettingsPageState(this._user);

  User? _user;

  bool showPassword = false;
  File? profileImage;

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }


  Future<void> edit(String what, String title, String oldValue) async {
    final isPassword = what == 'PASSWORD';
    final valueController =
    TextEditingController(text: isPassword ? '' : oldValue);
    final currentController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Edit $title'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            if (isPassword)
              TextField(
                controller: currentController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Current password',
                ),
              ),
            TextField(
              controller: valueController,
              obscureText: isPassword,
              decoration: InputDecoration(
                labelText: isPassword ? 'New password' : title,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: blue),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;


    final value =
    isPassword ? valueController.text : valueController.text.trim();

    try {
      final res = await HttpHandle.newBuilder()
          .requester()
          .apiOf('api/edit')
          .mappingOf(Mapper.POST)
          .json({
        'value': value,
        'what': what,
        'current': currentController.text,
      }).send();

      if (!mounted) return;

      if (!res.isSuccess) {
        _showMessage(res.errorMessage);
        return;
      }


      setState(() {
        switch (what) {
          case 'FIRST_NAME':
            _user!.firstName = value;
          case 'LAST_NAME':
            _user!.lastName = value;
          case 'EMAIL':
            _user!.email = value.toLowerCase();
          case 'PHONE':
            _user!.phone = value;
        }
      });
      _showMessage('$title has been changed!');
    } catch (e) {
      debugPrint('API error: $e');
      if (mounted) {
        _showMessage('Cannot reach the server. Check your connection.');
      }
    }
  }


  Future<void> chooseProfileImage() async {
    final picker = ImagePicker();

    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (pickedFile != null && mounted) {
      setState(() {
        profileImage = File(pickedFile.path);
      });
    }
  }


  Future<void> logOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log Out'),

        content: const Text(
          'Are you sure you want to log out?',
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              false,
            ),
            child: const Text('Cancel'),
          ),

          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: blue,
            ),
            onPressed: () => Navigator.pop(
              dialogContext,
              true,
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (confirmed == true) {
      _user = null;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => LoginPage(_user)), (route) => false);
    }
  }


  Widget profile() => Padding(
    padding: const EdgeInsets.only(
      top: 22,
      bottom: 22,
    ),

    child: Stack(
      alignment: Alignment.bottomRight,
      children: [
        GestureDetector(
          onTap: chooseProfileImage,

          child: Container(
            width: 132,
            height: 132,

            decoration: BoxDecoration(
              shape: BoxShape.circle,

              color: const Color(0xFFDCE9FF),

              border: Border.all(
                color: const Color(0xFFA9C8FF),
                width: 2,
              ),

              boxShadow: [
                BoxShadow(
                  color: blue.withOpacity(.10),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],

              image: profileImage != null
                  ? DecorationImage(
                image: FileImage(profileImage!),
                fit: BoxFit.cover,
              )
                  : null,
            ),

            child: profileImage == null
                ? const Icon(
              Icons.person,
              color: blue,
              size: 92,
            )
                : null,
          ),
        ),

        GestureDetector(
          onTap: chooseProfileImage,

          child: Container(
            padding: const EdgeInsets.all(9),

            decoration: const BoxDecoration(
              color: blue,
              shape: BoxShape.circle,
            ),

            child: const Icon(
              Icons.camera_alt,
              color: Colors.white,
              size: 23,
            ),
          ),
        ),
      ],
    ),
  );


  Widget infoCard({
    required String title,
    required String value,
    required IconData icon,
    bool editable = true,
    bool password = false,
    required void Function() fun,
  }) {
    final shown = password && !showPassword
        ? '••••••••'
        : value;


    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 6,
      ),

      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 13,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(23),

        border: Border.all(
          color: const Color(0xFFD8E6FF),
          width: 1.5,
        ),

        boxShadow: [
          BoxShadow(
            color: blue.withOpacity(.07),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: Row(
        children: [
          Icon(
            icon,
            color: blue,
            size: 43,
          ),

          const SizedBox(width: 18),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: darkBlue,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  shown,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(
                    color: mutedBlue,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          if (password)
            IconButton(
              tooltip: showPassword
                  ? 'Hide password'
                  : 'Show password',

              onPressed: () {
                setState(() {
                  showPassword = !showPassword;
                });
              },

              icon: Icon(
                showPassword
                    ? Icons.visibility_off
                    : Icons.visibility,
                color: blue,
              ),
            ),

          if (editable) ...[
            const SizedBox(width: 5),

            TextButton.icon(
              onPressed: fun ,

              icon: const Icon(
                Icons.edit,
                size: 20,
              ),

              label: const Text(
                'Edit',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              style: TextButton.styleFrom(
                foregroundColor: blue,
                backgroundColor: const Color(0xFFDCE9FF),

                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 13,
                ),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF1F6FF),

    appBar: AppBar(
      backgroundColor: blue,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,

      title: const Text(
        'Account Settings',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),

      leading: IconButton(
        tooltip: 'Back',
        icon: const Icon(
          Icons.arrow_back,
          size: 29,
        ),

        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Account Settings'),
            ),
          );
        },
      ),

      actions: [
        IconButton(
          tooltip: 'Settings',
          icon: const Icon(
            Icons.settings,
            size: 28,
          ),
          onPressed: () {},
        ),

        const SizedBox(width: 8),
      ],
    ),

    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF9FBFF),
            Color(0xFFEAF2FF),
          ],
        ),
      ),

      child: SafeArea(
        top: false,

        child: SingleChildScrollView(
          padding: const EdgeInsets.only(
            bottom: 24,
          ),

          child: Column(
            children: [
              profile(),

              infoCard(
                title: 'Name',
                value: _user!.firstName,
                icon: Icons.person,
                fun: () => edit('FIRST_NAME', 'Name', _user!.firstName),
              ),

              infoCard(
                title: 'Family Name',
                value: _user!.lastName,
                icon: Icons.groups,
                fun: () => edit('LAST_NAME', 'Family Name', _user!.lastName),
              ),

              infoCard(
                title: 'Email',
                value: _user!.email,
                icon: Icons.email,
                fun: () => edit('EMAIL', 'Email', _user!.email),
              ),

              infoCard(
                title: 'Mobile Number',
                value: _user!.phone,
                icon: Icons.phone,
                fun: () => edit('PHONE', 'Mobile Number', _user!.phone),
              ),

              infoCard(
                title: 'Password',
                value: "Unavailable",
                icon: Icons.lock,
                password: true,
                fun: () => edit('PASSWORD', 'Password', ''),
              ),

              infoCard(
                title: 'App Version',
                value: 'v1.0.0',
                icon: Icons.info,
                editable: false, fun: () {  },
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 34,
                ),

                child: SizedBox(
                  width: double.infinity,
                  height: 66,

                  child: ElevatedButton.icon(
                    onPressed: logOut,

                    icon: const Icon(
                      Icons.logout,
                      size: 29,
                    ),

                    label: const Text(
                      'Log Out',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: blue,
                      foregroundColor: Colors.white,
                      elevation: 5,
                      shadowColor: blue.withOpacity(.25),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  const Text(
                    'Already have an account? ',
                    style: TextStyle(
                      color: mutedBlue,
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Login screen is not included yet.',
                          ),
                        ),
                      );
                    },

                    child: const Text(
                      'Log In',
                      style: TextStyle(
                        color: blue,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    ),
  );
}