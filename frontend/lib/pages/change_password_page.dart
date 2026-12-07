/// This file is part of the Sandy Andryanto Resto Application.
///
/// Author:     Sandy Andryanto <sandy.andryanto.official@gmail.com>
/// Copyright:  2025
///
/// For full copyright and license information,
/// please view the LICENSE.md file distributed with this source code.
///
import 'package:flutter/material.dart';
import 'package:frontend/utils/api.dart';
import 'package:frontend/utils/nav.dart';
import 'package:frontend/widgets/alert.dart';
import 'package:shimmer/shimmer.dart';

class MyChangePasswordPage extends StatefulWidget {
  const MyChangePasswordPage({super.key});

  @override
  MyChangePasswordPageState createState() => MyChangePasswordPageState();
}

class MyChangePasswordPageState extends State<MyChangePasswordPage> {
  bool _obscure = true;
  bool _obscure_current = true;
  bool _obscure_confirm = true;

  String _errorMessage = "";
  String _successMessage = "";
  bool _loading = false;

  final _formKey = GlobalKey<FormState>();
  final _passwordCurrentController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();

  Future<void> onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _successMessage = "";
      _errorMessage = "";
    });
    try {
      final body = await Api.post('/api/profile/password', {
        'currentPassword': _passwordCurrentController.text,
        'password': _passwordController.text,
        'confirmPassword': _passwordConfirmController.text,
      });
      if (!mounted) return;
      _passwordCurrentController.clear();
      _passwordController.clear();
      _passwordConfirmController.clear();
      setState(() {
        _loading = false;
        _successMessage = body['message'].toString();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = e is ApiException ? e.message : e.toString();
      });
      if (e is ApiException && e.unauthorized) goToLogin(context);
    }
  }

  void goToProfile() {
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _passwordCurrentController.dispose();
    _passwordConfirmController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8f9fa),
      body: SingleChildScrollView(
        child: Container(
        margin: EdgeInsets.only(top: 50),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_errorMessage != "")
              Container(
                margin: EdgeInsets.only(bottom: 1),
                padding: EdgeInsets.only(left: 30, right: 30),
                child: MyAlert(
                  message: _errorMessage,
                  color: Colors.redAccent,
                  icon: Icons.close,
                ),
              ),
            if (_successMessage != "")
              Container(
                margin: EdgeInsets.only(bottom: 1),
                padding: EdgeInsets.only(left: 30, right: 30),
                child: MyAlert(
                  message: _successMessage,
                  color: Colors.green,
                  icon: Icons.check,
                ),
              ),
            Container(
              margin: EdgeInsets.only(top: 30),
              child: Center(
                child: Text(
                  "Please fill in the fields below to update current password.",
                  style: TextStyle(fontSize: 13, color: Colors.black),
                ),
              ),
            ),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  Container(
                    margin: EdgeInsets.only(top: 15),
                    padding: EdgeInsets.only(left: 30, right: 30),
                    child: TextFormField(
                      enabled: !_loading,
                      controller: _passwordCurrentController,
                      obscureText: _obscure_current,
                      decoration: InputDecoration(
                        labelText: 'Current Password',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure_current
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscure_current = !_obscure_current;
                            });
                          },
                        ),
                      ),
                      validator:
                          (value) =>
                              value == null || value.isEmpty
                                  ? 'Enter Current password'
                                  : null,
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(top: 15),
                    padding: EdgeInsets.only(left: 30, right: 30),
                    child: TextFormField(
                      enabled: !_loading,
                      controller: _passwordController,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        labelText: 'New Password',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure ? Icons.visibility_off : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscure = !_obscure;
                            });
                          },
                        ),
                      ),
                      validator:
                          (value) =>
                              value == null || value.isEmpty
                                  ? 'Enter New password'
                                  : null,
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(top: 15),
                    padding: EdgeInsets.only(left: 30, right: 30),
                    child: TextFormField(
                      enabled: !_loading,
                      controller: _passwordConfirmController,
                      obscureText: _obscure_confirm,
                      decoration: InputDecoration(
                        labelText: 'New Password Confirmation',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure_confirm
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscure_confirm = !_obscure_confirm;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Confirm your password';
                        }
                        if (value != _passwordController.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: 50,
                    margin: EdgeInsets.only(top: 15),
                    padding: EdgeInsets.only(left: 30, right: 30),
                    child:
                        _loading
                            ? Shimmer.fromColors(
                              baseColor: Colors.grey,
                              highlightColor: Colors.white54,
                              child: Container(
                                width: 200,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                            )
                            : ElevatedButton(
                              onPressed: () {
                                onSubmit();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xff0d6efd),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(width: 8),
                                  Text(
                                    'Change Current Password',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                  ),
                  Container(
                    width: double.infinity,
                    height: 50,
                    margin: EdgeInsets.only(top: 5),
                    padding: EdgeInsets.only(left: 30, right: 30),
                    child: ElevatedButton(
                      onPressed: () {
                        goToProfile();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrangeAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(width: 8),
                          Text(
                            ' Back To Profile',
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
