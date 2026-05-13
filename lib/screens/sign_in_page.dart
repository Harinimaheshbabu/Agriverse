// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:agriverse/l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../theme/theme.dart';

enum LoginMethod { email, phone }

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {

  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;
  bool loading = false;
  LoginMethod loginMethod = LoginMethod.email;

  @override
  void dispose() {
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // -----------------------------------------
  // LOGIN
  // -----------------------------------------
  Future<void> loginUser() async {
    String password = passwordController.text.trim();
    String email = emailController.text.trim();
    String phone = phoneController.text.trim();

    final l10n = AppLocalizations.of(context)!;

    if (password.isEmpty) {
      _showMessage(l10n.pleaseEnterPassword);
      return;
    }

    String loginEmail;

    if (loginMethod == LoginMethod.phone) {
      if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
        _showMessage(l10n.enterValidPhoneNumber);
        return;
      }
      loginEmail = "$phone@agriverse.app";
    } else {
      if (email.isEmpty) {
        _showMessage(l10n.pleaseEnterEmail);
        return;
      }
      loginEmail = email;
    }

    setState(() => loading = true);

    try {
      await _agentLog(
        hypothesisId: 'H2',
        location: 'sign_in_page.dart:loginUser',
        message: 'Attempting login',
        data: {
          'method': loginMethod.name,
          'emailUsed': loginEmail,
        },
      );

      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: loginEmail,
        password: password,
      );

      await _agentLog(
        hypothesisId: 'H2',
        location: 'sign_in_page.dart:loginUser',
        message: 'Login success',
        data: {
          'method': loginMethod.name,
          'emailUsed': loginEmail,
        },
      );

      Navigator.pushNamed(context, AppRoutes.dashboard);

    } on FirebaseAuthException catch (e) {
      String errorMsg = l10n.loginFailed;

      if (e.code == 'user-not-found') {
        errorMsg = l10n.noUserFound;
      } else if (e.code == 'wrong-password') {
        errorMsg = l10n.incorrectPassword;
      } else if (e.code == 'invalid-email') {
        errorMsg = l10n.invalidEmailFormat;
      }

      await _agentLog(
        hypothesisId: 'H2',
        location: 'sign_in_page.dart:loginUser',
        message: 'Login failed',
        data: {
          'code': e.code,
          'message': e.message,
        },
      );

      _showMessage(errorMsg);
    } finally {
      setState(() => loading = false);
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

  // -----------------------------------------
  // UI
  // -----------------------------------------
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 30),

            // ⭐ LOGO AT TOP
            Image.asset(
              "assets/images/logo.png",
              height: 120,
            ),

            const SizedBox(height: 10),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    // ⭐ MAIN FORM BOX
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: AppTheme.cardShadow,
                      ),
                      child: Column(
                        children: [
                          _loginMethodSelector(context),
                          const SizedBox(height: 20),

                          if (loginMethod == LoginMethod.phone)
                            _buildPhoneField(context),
                          if (loginMethod == LoginMethod.email)
                            _buildEmailField(context),
                          const SizedBox(height: 20),

                          _buildPasswordField(context),
                          const SizedBox(height: 30),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: loading ? null : loginUser,
                              child: loading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white)
                                  : Text(
                                      l10n.login,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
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
                          l10n.dontHaveAccount,
                          style: TextStyle(color: colorScheme.onSurface),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(
                                context, AppRoutes.signUp);
                          },
                          child: Text(
                            l10n.signUp,
                            style: TextStyle(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ⭐ CONTINUE AS GUEST (Bottom SafeArea)
            Padding(
              padding: const EdgeInsets.only(bottom: 10, top: 5),
              child: GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.dashboard);
                },
                child: Text(
                  l10n.continueAsGuest,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -----------------------------------------
  // WIDGETS
  // -----------------------------------------
  Widget _loginMethodSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _methodButton(context, l10n.email, loginMethod == LoginMethod.email, () {
          setState(() => loginMethod = LoginMethod.email);
        }),
        const SizedBox(width: 22),
        _methodButton(context, l10n.phone, loginMethod == LoginMethod.phone, () {
          setState(() => loginMethod = LoginMethod.phone);
        }),
      ],
    );
  }

  Widget _methodButton(BuildContext context, String text, bool active, VoidCallback onTap) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        style: TextStyle(
          color: active ? colorScheme.primary : colorScheme.onSurface.withOpacity(0.5),
          fontSize: 16,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          decoration: active ? TextDecoration.underline : TextDecoration.none,
        ),
      ),
    );
  }

  Widget _buildPhoneField(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return _inputContainer(
      context: context,
      child: TextField(
        controller: phoneController,
        keyboardType: TextInputType.number,
        maxLength: 10,
        decoration: InputDecoration(
          border: InputBorder.none,
          counterText: "",
          hintText: l10n.phoneNumber,
          prefixIcon: Icon(Icons.phone, color: colorScheme.primary),
        ),
      ),
    );
  }

  Widget _buildEmailField(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return _inputContainer(
      context: context,
      child: TextField(
        controller: emailController,
        keyboardType: TextInputType.emailAddress,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: l10n.email,
          prefixIcon: Icon(Icons.email, color: colorScheme.primary),
        ),
      ),
    );
  }

  Widget _buildPasswordField(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return _inputContainer(
      context: context,
      child: Row(
        children: [
          Icon(Icons.lock, color: colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: passwordController,
              obscureText: obscurePassword,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: l10n.password,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() => obscurePassword = !obscurePassword);
            },
            child: Icon(
              obscurePassword ? Icons.visibility : Icons.visibility_off,
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputContainer({required BuildContext context, required Widget child}) {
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
