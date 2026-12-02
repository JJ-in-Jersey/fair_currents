import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_links/app_links.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_panel_style.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AppLinks appLinks = AppLinks();
  StreamSubscription<Uri>? linkSubscription;
  final emailController = TextEditingController();
  bool sendingLink = false;
  String message = '';
  String? pendingEmailLink;


@override
void initState() {
  super.initState();

  if (kIsWeb) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      handleIncomingLink(Uri.base);
    });
  } else {
    linkSubscription = appLinks.uriLinkStream.listen((uri) {
      handleIncomingLink(uri);
    });
  }
}

Future<void> handleIncomingLink(Uri uri) async {
  // Firebase may wrap the actual sign-in link inside a "link" parameter.
  final nestedLink = uri.queryParameters['link'];

  final signInUri = nestedLink != null
      ? Uri.parse(nestedLink)
      : uri;

  final emailLink = signInUri.toString();

  if (!signInUri.queryParameters.containsKey('oobCode')) {
    return;
  }

  if (!FirebaseAuth.instance.isSignInWithEmailLink(emailLink)) {
    if (mounted) {
      setState(() {
        message = 'This page did not receive a valid email sign-in link.';
      });
    }
    return;
  }

  final prefs = await SharedPreferences.getInstance();
  final email = prefs.getString('emailForSignIn');

  if (email == null || email.isEmpty) {
    if (!mounted) return;

    setState(() {
      pendingEmailLink = emailLink;
      message =
          'Enter the email address that received this sign-in link, then tap Complete sign-in.';
    });
    return;
  }

  try {
    await FirebaseAuth.instance.signInWithEmailLink(
      email: email,
      emailLink: emailLink,
    );

    await prefs.remove('emailForSignIn');
  } catch (e) {
    if (!mounted) return;

    setState(() {
      message = 'Sign-in failed: $e';
    });
  }
}

@override
void dispose() {
  linkSubscription?.cancel();
  emailController.dispose();
  super.dispose();
}

  Future<void> sendSignInLink() async {
    final email = emailController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      setState(() => message = 'Please enter a valid email address.');
      return;
    }

    setState(() {
      sendingLink = true;
      message = '';
    });

    try {
      
      final settings = ActionCodeSettings(
        url: 'https://fair-currents-78c96.web.app/finishSignIn',
        handleCodeInApp: true,
        iOSBundleId: 'com.example.fairCurrents',
      );


      await FirebaseAuth.instance.sendSignInLinkToEmail(
        email: email,
        actionCodeSettings: settings,
      );

      final prefs = await SharedPreferences.getInstance();
await prefs.setString('emailForSignIn', email);

      if (!mounted) return;
      setState(() {
        message = 'Check your email for your sign-in link.';
      });
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        message = e.message ?? 'Unable to send the sign-in link.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        message = 'Something went wrong. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => sendingLink = false);
      }
    }
  }


Future<void> completePendingSignIn() async {
  final email = emailController.text.trim();
  final emailLink = pendingEmailLink;

  if (email.isEmpty || !email.contains('@')) {
    setState(() {
      message = 'Please enter a valid email address.';
    });
    return;
  }

  if (emailLink == null) return;

  setState(() {
    sendingLink = true;
    message = '';
  });

  try {
    await FirebaseAuth.instance.signInWithEmailLink(
      email: email,
      emailLink: emailLink,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('emailForSignIn');

    if (!mounted) return;

    setState(() {
      pendingEmailLink = null;
      message = '';
    });
  } on FirebaseAuthException catch (e) {
    if (!mounted) return;

    setState(() {
      message = e.message ?? 'Sign-in failed. Please check the email address and link.';
    });
  } finally {
    if (mounted) {
      setState(() => sendingLink = false);
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/fc III logo.png',
            fit: BoxFit.cover,
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 28,
                    ),
                    decoration: AppPanelStyle.standard,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'FAIR CURRENTS',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                            fontFamily: 'Goudy',
                            fontStyle: FontStyle.italic,
                              fontSize: 42,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          decoration: const InputDecoration(
                            labelText: 'EMAIL ADDRESS',
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            labelStyle: TextStyle(
                              fontSize: 18,
                              color: Colors.black,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.navy,
                                width: 2,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColors.navy,
                                width: 2.5,
                              ),
                            ),
                          ),
                          style: const TextStyle(fontSize: 18),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.navy.withValues(alpha: 0.50),                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                vertical: 13,
                                horizontal: 20,
                              ),
                              textStyle: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                              elevation: 0,
                            ),
                            onPressed: sendingLink
                                ? null
                                : (pendingEmailLink != null
                                    ? completePendingSignIn
                                    : sendSignInLink),
                            child: Text(
                              sendingLink
                                  ? 'Please wait…'
                                  : pendingEmailLink != null
                                      ? 'COMPLETE SIGN-IN'
                                      : 'SEND SIGN-IN LINK',
                            ),
                          ),
                        ),
                        if (message.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            message,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}