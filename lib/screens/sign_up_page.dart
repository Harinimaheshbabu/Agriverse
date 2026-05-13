// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:agriverse/l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../theme/theme.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  bool isFarmer = true;
  bool usePhone = true;
  bool loading = false;

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool phoneValid = false;
  bool emailValid = false;
  bool nextEnabled = false;
  bool obscurePassword = true;

  Timer? _maskTimer;

  @override
  void dispose() {
    _maskTimer?.cancel();
    super.dispose();
  }

  // --------------------------------------------------------
  // 🔥 SIGN UP USER
  // --------------------------------------------------------
  Future<void> _signUpUser() async {
    if (!nextEnabled) return;

    setState(() => loading = true);

    try {
      // Email validation
      if (!usePhone && !emailValid) {
        _showMessage("Enter a valid email address");
        setState(() => loading = false);
        return;
      }

      String emailValue = usePhone
          ? "${phoneController.text.trim()}@agriverse.app"
          : emailController.text.trim();

      // Create Firebase Auth user
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: emailValue,
        password: passwordController.text.trim(),
      );

      await _agentLog(
        hypothesisId: 'H2',
        location: 'sign_up_page.dart:_signUpUser',
        message: 'Signup auth success',
        data: {'uid': userCredential.user?.uid, 'usingPhone': usePhone},
      );

      // Save extra data to Firestore
      await FirebaseFirestore.instance
          .collection("users")
          .doc(userCredential.user!.uid)
          .set({
        "email": usePhone ? "" : emailController.text.trim(),
        "phone": usePhone ? phoneController.text.trim() : "",
        "role": isFarmer ? "farmer" : "consumer",
        "createdAt": FieldValue.serverTimestamp(),
      });

      await _agentLog(
        hypothesisId: 'H2',
        location: 'sign_up_page.dart:_signUpUser',
        message: 'Firestore user profile saved',
        data: {'uid': userCredential.user?.uid},
      );

      // Navigate to next page
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.farmerDetails,
        arguments: {
          "phone": phoneController.text.trim(),
          "email": emailController.text.trim(),
          "role": isFarmer ? "farmer" : "consumer",
        },
      );
    } on FirebaseAuthException catch (e) {
      final l10n = AppLocalizations.of(context)!;
      _showMessage(_firebaseErrorMessage(e.code, l10n));
      await _agentLog(
        hypothesisId: 'H2',
        location: 'sign_up_page.dart:_signUpUser',
        message: 'Signup failed',
        data: {'code': e.code, 'message': e.message},
      );
    } finally {
      setState(() => loading = false);
    }
  }

  String _firebaseErrorMessage(String code, AppLocalizations l10n) {
    switch (code) {
      case "email-already-in-use":
        return l10n.accountAlreadyExists;
      case "weak-password":
        return l10n.passwordTooWeak;
      case "invalid-email":
        return l10n.invalidEmail;
      default:
        return l10n.signupFailed;
    }
  }

  void _showMessage(String msg) {
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: theme.colorScheme.primary,
      ),
    );
  }

  // --------------------------------------------------------
  // VALIDATIONS
  // --------------------------------------------------------
  void _validatePhone(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), "");
    if (digits != value) {
      phoneController.text = digits;
      phoneController.selection =
          TextSelection.fromPosition(TextPosition(offset: digits.length));
    }

    setState(() {
      phoneValid = digits.length == 10;
      _updateStatus();
    });
  }

  void _validateEmail(String value) {
    emailValid = RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value);
    setState(() => _updateStatus());
  }

  void _updateStatus() {
    if (usePhone) {
      nextEnabled = phoneValid && passwordController.text.isNotEmpty;
    } else {
      nextEnabled = emailValid && passwordController.text.isNotEmpty;
    }
  }

  // --------------------------------------------------------
  // UI
  // --------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Column(
            children: [
              const SizedBox(height: 30),

              Image.asset("assets/images/logo.png", height: 120),

              const SizedBox(height: 15),

              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _accountSelector(context),
                    const SizedBox(height: 25),
                    _loginMethodSelector(context),
                    const SizedBox(height: 18),
                    usePhone ? _phoneField(context) : _emailField(context),

                    if (usePhone &&
                        !phoneValid &&
                        phoneController.text.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          l10n.enterValidPhone,
                          style:
                              const TextStyle(color: Colors.red, fontSize: 13),
                        ),
                      ),

                    const SizedBox(height: 20),
                    _passwordField(context),

                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed:
                            nextEnabled && !loading ? _signUpUser : null,
                        child: loading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : Text(
                                l10n.signUp,
                                style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600),
                              ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "${l10n.haveAccount} ",
                    style: TextStyle(color: colorScheme.onSurface),
                  ),
                  GestureDetector(
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.signIn),
                    child: Text(
                      l10n.signIn,
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------
  // WIDGETS
  // --------------------------------------------------------
  Widget _accountSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(child: _roleButton(context, l10n.farmer, isFarmer)),
        Expanded(child: _roleButton(context, l10n.consumer, !isFarmer)),
      ],
    );
  }

  Widget _roleButton(BuildContext context, String label, bool active) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: () => setState(
        () => isFarmer = (label == AppLocalizations.of(context)!.farmer),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? colorScheme.primary : colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: active ? Colors.white : colorScheme.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _loginMethodSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _methodButton(context, l10n.phone, usePhone, () {
          setState(() {
            usePhone = true;
            _updateStatus();
          });
        }),
        const SizedBox(width: 22),
        _methodButton(context, l10n.email, !usePhone, () {
          setState(() {
            usePhone = false;
            _updateStatus(); 
          });
        }),
      ],
    );
  }

  Widget _methodButton(
      BuildContext context, String text, bool active, VoidCallback onTap) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        style: TextStyle(
          color: active
              ? colorScheme.primary
              : colorScheme.onSurface.withOpacity(.5),
          fontSize: 16,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          decoration:
              active ? TextDecoration.underline : TextDecoration.none,
        ),
      ),
    );
  }

  Widget _phoneField(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return _inputBox(
      context,
      TextField(
        controller: phoneController,
        maxLength: 10,
        keyboardType: TextInputType.number,
        onChanged: _validatePhone,
        decoration: InputDecoration(
          border: InputBorder.none,
          counterText: "",
          prefixIcon: Icon(Icons.phone, color: colorScheme.primary),
          hintText: l10n.phoneNumber,
        ),
      ),
    );
  }

  Widget _emailField(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return _inputBox(
      context,
      TextField(
        controller: emailController,
        keyboardType: TextInputType.emailAddress,
        onChanged: _validateEmail,
        decoration: InputDecoration(
          border: InputBorder.none,
          prefixIcon: Icon(Icons.email, color: colorScheme.primary),
          hintText: l10n.email,
        ),
      ),
    );
  }

  Widget _passwordField(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return _inputBox(
      context,
      Row(
        children: [
          Icon(Icons.lock, color: colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: passwordController,
              obscureText: obscurePassword,
              onChanged: (v) => _updateStatus(),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: l10n.password,
              ),
            ),
          ),
          GestureDetector(
            onTap: () =>
                setState(() => obscurePassword = !obscurePassword),
            child: Icon(
              obscurePassword ? Icons.visibility : Icons.visibility_off,
              color: colorScheme.primary,
            ),
          )
        ],
      ),
    );
  }

  Widget _inputBox(BuildContext context, Widget child) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: child,
    );
  }
}

// #region agent log
Future<void> _agentLog({
  required String hypothesisId,
  required String location,
  required String message,
  required Map<String, dynamic> data,
}) async {
  final payload = {
    'sessionId': 'debug-session',
    'runId': 'initial',
    'hypothesisId': hypothesisId,
    'location': location,
    'message': message,
    'data': data,
    'timestamp': DateTime.now().millisecondsSinceEpoch,
  };

  try {
    final file = File(r'e:\agriverse_new\.cursor\debug.log');
    await file.writeAsString('${jsonEncode(payload)}\n',
        mode: FileMode.append, flush: true);
  } catch (_) {
    // ignore logging errors
  }
}
// #endregion
