import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drayve/widgets/animated_background.dart';

class AuthPage
    extends
        StatefulWidget {
  const AuthPage({super.key});

  @override
  State<
    AuthPage
  >
  createState() => _AuthPageState();
}

class _AuthPageState
    extends
        State<
          AuthPage
        >
    with
        SingleTickerProviderStateMixin {
  bool isSignIn = true;
  bool _isSubmitting = false;

  // State untuk visibilitas password
  bool _obscureSignInPassword = true;
  bool _obscureSignUpPassword = true;

  final _signInEmailController = TextEditingController();
  final _signInPasswordController = TextEditingController();
  final _signUpNameController = TextEditingController();
  final _signUpEmailController = TextEditingController();
  final _signUpPasswordController = TextEditingController();

  final _signInFormKey =
      GlobalKey<
        FormState
      >();
  final _signUpFormKey =
      GlobalKey<
        FormState
      >();

  void toggleView() {
    setState(() {
      isSignIn = !isSignIn;
      // Reset visibilitas saat pindah tab
      _obscureSignInPassword = true;
      _obscureSignUpPassword = true;
    });
  }

  @override
  void dispose() {
    _signInEmailController.dispose();
    _signInPasswordController.dispose();
    _signUpNameController.dispose();
    _signUpEmailController.dispose();
    _signUpPasswordController.dispose();
    super.dispose();
  }

  Future<
    void
  >
  _handleForgotPassword() async {
    final email = _signInEmailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Masukkan email terlebih dahulu.',
          ),
        ),
      );
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Tautan reset password dikirim ke email.',
          ),
        ),
      );
    } on FirebaseAuthException catch (
      error
    ) {
      if (error.code == 'popup-closed-by-user' ||
          error.code == 'cancelled-popup-request') {
        return;
      }
      _showAuthError(
        error,
      );
    }
  }

  void _showAuthError(
    FirebaseAuthException error,
  ) {
    final message = switch (error.code) {
      'invalid-email' => 'Format email tidak valid.',
      'user-not-found' ||
      'invalid-credential' => 'Email atau password salah.',
      'wrong-password' => 'Email atau password salah.',
      'email-already-in-use' => 'Email ini sudah terdaftar.',
      'weak-password' => 'Password terlalu lemah. Gunakan minimal 6 karakter.',
      'operation-not-allowed' => 'Metode otentikasi belum diaktifkan di Firebase.',
      'network-request-failed' => 'Koneksi internet bermasalah. Coba lagi.',
      'popup-blocked' => 'Pop-up login diblokir browser. Izinkan pop-up lalu coba lagi.',
      'unauthorized-domain' => 'Domain ini belum diizinkan di Firebase Authentication.',
      'internal-error' => 'Akses Firebase Auth ditolak di domain ini (cek HTTP Referrer API Key untuk localhost di Google Cloud Console).',
      _ => (error.message != null &&
              error.message!.trim().isNotEmpty &&
              error.message!.trim() != 'Error')
          ? error.message!
          : 'Autentikasi gagal (${error.code}). Silakan coba lagi.',
    };
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).clearSnackBars();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.montserrat(),
        ),
        backgroundColor: const Color(
          0xFFE8002D,
        ),
        duration: const Duration(
          seconds: 4,
        ),
      ),
    );
  }

  Future<
    void
  >
  _submitSignIn() async {
    if (!_signInFormKey.currentState!.validate() ||
        _isSubmitting)
      return;
    setState(
      () => _isSubmitting = true,
    );
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _signInEmailController.text.trim(),
        password: _signInPasswordController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            "Login successful!",
          ),
          backgroundColor: Color(
            0xFFE8002D,
          ),
        ),
      );
      Navigator.pop(
        context,
        true,
      );
    } on FirebaseAuthException catch (
      error
    ) {
      if (error.code == 'popup-closed-by-user' ||
          error.code == 'cancelled-popup-request') {
        return;
      }
      _showAuthError(
        error,
      );
    } finally {
      if (mounted)
        setState(
          () => _isSubmitting = false,
        );
    }
  }

  Future<
    void
  >
  _submitSignUp() async {
    if (!_signUpFormKey.currentState!.validate() ||
        _isSubmitting)
      return;
    setState(
      () => _isSubmitting = true,
    );
    try {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _signUpEmailController.text.trim(),
        password: _signUpPasswordController.text,
      );
      final user = credential.user;
      final name = _signUpNameController.text.trim();
      await user?.updateDisplayName(
        name,
      );

      if (user !=
          null) {
        await FirebaseFirestore.instance
            .collection(
              'users',
            )
            .doc(
              user.uid,
            )
            .set({
              'uid': user.uid,
              'name': name,
              'email': user.email,
              'createdAt': FieldValue.serverTimestamp(),
            });
      }

      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            "Account created successfully! Please Login.",
          ),
          backgroundColor: Color(
            0xFFE8002D,
          ),
        ),
      );
      toggleView();
    } on FirebaseAuthException catch (
      error
    ) {
      if (error.code == 'popup-closed-by-user' ||
          error.code == 'cancelled-popup-request') {
        return;
      }
      _showAuthError(
        error,
      );
    } catch (
      error
    ) {
      if (mounted) {
        try {
          await FirebaseAuth.instance.signOut();
        } catch (
          _
        ) {}
        _showAuthError(
          FirebaseAuthException(
            code: 'unknown',
            message: 'Akun mungkin sudah dibuat, tetapi profil gagal disimpan. Periksa Firestore Rules dan coba login.',
          ),
        );
      }
    } finally {
      if (mounted)
        setState(
          () => _isSubmitting = false,
        );
    }
  }

  Future<
    void
  >
  _handleSocialLogin(
    AuthProvider provider,
  ) async {
    if (_isSubmitting) return;
    setState(
      () => _isSubmitting = true,
    );
    try {
      final UserCredential credential;
      if (kIsWeb) {
        credential = await FirebaseAuth.instance.signInWithPopup(provider);
      } else if (provider is GoogleAuthProvider) {
        // Android/iOS: login Google native lalu tukar token ke Firebase.
        final googleSignIn = GoogleSignIn();
        // Sign out dulu agar pemilih akun Google selalu muncul.
        await googleSignIn.signOut();
        final googleUser = await googleSignIn.signIn();
        if (googleUser == null) return; // user membatalkan login
        final googleAuth = await googleUser.authentication;
        credential = await FirebaseAuth.instance.signInWithCredential(
          GoogleAuthProvider.credential(
            accessToken: googleAuth.accessToken,
            idToken: googleAuth.idToken,
          ),
        );
      } else {
        credential = await FirebaseAuth.instance.signInWithProvider(provider);
      }
      final user = credential.user;
      if (user !=
          null) {
        try {
          final userDoc = FirebaseFirestore.instance
              .collection(
                'users',
              )
              .doc(
                user.uid,
              );
          final docSnapshot = await userDoc.get();
          if (!docSnapshot.exists) {
            await userDoc.set({
              'uid': user.uid,
              'name':
                  user.displayName ??
                  'F1 Enthusiast',
              'email':
                  user.email ??
                  '',
              if (user.photoURL != null && user.photoURL!.isNotEmpty)
                'photoURL': user.photoURL,
              'createdAt': FieldValue.serverTimestamp(),
            });
          } else if (user.photoURL != null && user.photoURL!.isNotEmpty) {
            await userDoc.set(
              {
                'uid': user.uid,
                'photoURL': user.photoURL,
              },
              SetOptions(merge: true),
            );
          }
        } catch (_) {}
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          SnackBar(
            content: Text(
              "Welcome, ${user.displayName ?? 'F1 Enthusiast'}!",
            ),
            backgroundColor: const Color(
              0xFFE8002D,
            ),
          ),
        );
        Navigator.pop(
          context,
          true,
        );
      }
    } on FirebaseAuthException catch (
      error
    ) {
      if (error.code == 'popup-closed-by-user' ||
          error.code == 'cancelled-popup-request') {
        return;
      }
      _showAuthError(
        error,
      );
    } on PlatformException catch (error) {
      // Error dari Google Play Services (mis. ApiException 7 = network_error).
      if (mounted) {
        final msg = error.code == 'network_error'
            ? 'Gagal terhubung ke Google. Periksa koneksi internet lalu coba lagi.'
            : 'Login Google gagal (${error.code}).';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: const Color(0xFFE8002D),
          ),
        );
      }
    } finally {
      if (mounted)
        setState(
          () => _isSubmitting = false,
        );
    }
  }

  void _signInWithGoogle() => _handleSocialLogin(
    GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'}),
  );
  void _showUnavailable() {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Fitur ini belum tersedia',
          style: GoogleFonts.montserrat(),
        ),
      ),
    );
  }

  void _signInWithFacebook() => _showUnavailable();
  void _signInWithTwitter() => _showUnavailable();

  @override
  Widget build(
    BuildContext context,
  ) {
    double screenWidth = MediaQuery.of(
      context,
    ).size.width;
    bool isMobile =
        screenWidth <
        800;
    double formWidth = isMobile
        ? screenWidth *
              0.9
        : 900;
    const double formHeight = 650;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const Positioned.fill(
            child: AnimatedBackground(),
          ),
          if (isMobile)
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(context),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.arrow_back_ios,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'BACK',
                                style: GoogleFonts.montserrat(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Container(
                          width: formWidth,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 24,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.75),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.5),
                                blurRadius: 30,
                                offset: const Offset(0, 15),
                              ),
                            ],
                          ),
                          child: _buildMobileView(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(
                  24.0,
                ),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.pop(context),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.arrow_back_ios,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'BACK',
                          style: GoogleFonts.montserrat(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: Container(
                width: formWidth,
                height: formHeight,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(
                    0.75,
                  ),
                  borderRadius: BorderRadius.circular(
                    24,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(
                        0.5,
                      ),
                      blurRadius: 30,
                      offset: const Offset(
                        0,
                        15,
                      ),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    24,
                  ),
                  child: _buildDesktopSlidingView(
                    formWidth,
                    formHeight,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDesktopSlidingView(
    double width,
    double height,
  ) {
    return Stack(
      children: [
        Positioned(
          top: 0,
          bottom: 0,
          left: 0,
          width:
              width /
              2,
          child: _buildSignInForm(),
        ),
        Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          width:
              width /
              2,
          child: _buildSignUpForm(),
        ),
        AnimatedPositioned(
          duration: const Duration(
            milliseconds: 600,
          ),
          curve: Curves.easeInOutCubic,
          top: 0,
          bottom: 0,
          left: isSignIn
              ? width /
                    2
              : 0,
          width:
              width /
              2,
          child: Container(
            decoration: const BoxDecoration(
              color: Color(
                0xFFE8002D,
              ),
            ),
            child: Center(
              child: isSignIn
                  ? _buildOverlayRight()
                  : _buildOverlayLeft(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'DRAYVE',
          style: TextStyle(
            fontFamily: 'Ethnocentric',
            fontStyle: FontStyle.italic,
            fontSize: 24,
            color: Color(0xFFE8002D),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          isSignIn ? 'Welcome Back' : 'Create Account',
          maxLines: 1,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isSignIn
              ? 'Login to continue to your account'
              : 'Create your DRAYVE account',
          textAlign: TextAlign.center,
          style: GoogleFonts.montserrat(
            color: Colors.white60,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 24),
        Form(
          key: isSignIn ? _signInFormKey : _signUpFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isSignIn) ...[
                _buildTextField(
                  Icons.person_outline,
                  'Name',
                  controller: _signUpNameController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
              ],
              _buildTextField(
                Icons.email_outlined,
                'Email',
                controller: isSignIn
                    ? _signInEmailController
                    : _signUpEmailController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!value.contains('@')) {
                    return 'Email must contain @';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              _buildTextField(
                Icons.lock_outline,
                'Password',
                controller: isSignIn
                    ? _signInPasswordController
                    : _signUpPasswordController,
                isPassword: true,
                isObscure: isSignIn
                    ? _obscureSignInPassword
                    : _obscureSignUpPassword,
                onTogglePassword: () => setState(() {
                  if (isSignIn) {
                    _obscureSignInPassword = !_obscureSignInPassword;
                  } else {
                    _obscureSignUpPassword = !_obscureSignUpPassword;
                  }
                }),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              if (isSignIn) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: _handleForgotPassword,
                    child: Text(
                      'Forgot your password?',
                      style: GoogleFonts.montserrat(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isSignIn ? _submitSignIn : _submitSignUp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE8002D),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    isSignIn ? 'LOGIN' : 'SIGN UP',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(child: Divider(color: Colors.white24)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'OR CONTINUE WITH',
                style: GoogleFonts.montserrat(
                  color: Colors.white54,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Expanded(child: Divider(color: Colors.white24)),
          ],
        ),
        const SizedBox(height: 16),
        _buildSocialIcons(),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              isSignIn
                  ? "Don't have an account? "
                  : 'Already have an account? ',
              style: GoogleFonts.montserrat(
                color: Colors.white60,
                fontSize: 13,
              ),
            ),
            TextButton(
              onPressed: toggleView,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                isSignIn ? 'Sign Up' : 'Login',
                style: GoogleFonts.montserrat(
                  color: const Color(0xFFE8002D),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSignInForm() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 40.0,
      ),
      child: Form(
        key: _signInFormKey,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Login to DRAYVE",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(
              height: 24,
            ),
            _buildSocialIcons(),
            const SizedBox(
              height: 16,
            ),
            Text(
              "or use your email account",
              style: GoogleFonts.montserrat(
                color: Colors.white38,
                fontSize: 12,
              ),
            ),
            const SizedBox(
              height: 16,
            ),
            _buildTextField(
              Icons.email_outlined,
              "Email",
              controller: _signInEmailController,
              validator:
                  (
                    value,
                  ) {
                    if (value ==
                            null ||
                        value.isEmpty)
                      return 'Please enter your email';
                    if (!value.contains(
                      '@',
                    ))
                      return 'Email must contain @';
                    return null;
                  },
            ),
            const SizedBox(
              height: 16,
            ),
            _buildTextField(
              Icons.lock_outline,
              "Password",
              controller: _signInPasswordController,
              isPassword: true,
              isObscure: _obscureSignInPassword,
              onTogglePassword: () => setState(
                () => _obscureSignInPassword = !_obscureSignInPassword,
              ),
              validator:
                  (
                    value,
                  ) {
                    if (value ==
                            null ||
                        value.isEmpty)
                      return 'Please enter your password';
                    if (value.length <
                        6)
                      return 'Password must be at least 6 characters';
                    return null;
                  },
            ),
            const SizedBox(
              height: 16,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: _handleForgotPassword,
                  child: Text(
                    "Forgot your password?",
                    style: GoogleFonts.montserrat(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(
              height: 32,
            ),
            ElevatedButton(
              onPressed: _submitSignIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(
                  0xFFE8002D,
                ),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 48,
                  vertical: 18,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    30,
                  ),
                ),
              ),
              child: Text(
                "LOGIN",
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignUpForm() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 40.0,
      ),
      child: Form(
        key: _signUpFormKey,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Create Account",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(
              height: 24,
            ),
            _buildSocialIcons(),
            const SizedBox(
              height: 16,
            ),
            Text(
              "or use email for registration",
              style: GoogleFonts.montserrat(
                color: Colors.white38,
                fontSize: 12,
              ),
            ),
            const SizedBox(
              height: 16,
            ),
            _buildTextField(
              Icons.person_outline,
              "Name",
              controller: _signUpNameController,
              validator:
                  (
                    value,
                  ) {
                    if (value ==
                            null ||
                        value.isEmpty)
                      return 'Please enter your name';
                    return null;
                  },
            ),
            const SizedBox(
              height: 16,
            ),
            _buildTextField(
              Icons.email_outlined,
              "Email",
              controller: _signUpEmailController,
              validator:
                  (
                    value,
                  ) {
                    if (value ==
                            null ||
                        value.isEmpty)
                      return 'Please enter your email';
                    if (!value.contains(
                      '@',
                    ))
                      return 'Email must contain @';
                    return null;
                  },
            ),
            const SizedBox(
              height: 16,
            ),
            _buildTextField(
              Icons.lock_outline,
              "Password",
              controller: _signUpPasswordController,
              isPassword: true,
              isObscure: _obscureSignUpPassword,
              onTogglePassword: () => setState(
                () => _obscureSignUpPassword = !_obscureSignUpPassword,
              ),
              validator:
                  (
                    value,
                  ) {
                    if (value ==
                            null ||
                        value.isEmpty)
                      return 'Please enter your password';
                    if (value.length <
                        6)
                      return 'Password must be at least 6 characters';
                    return null;
                  },
            ),
            const SizedBox(
              height: 32,
            ),
            ElevatedButton(
              onPressed: _submitSignUp,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(
                  0xFFE8002D,
                ),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 48,
                  vertical: 18,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    30,
                  ),
                ),
              ),
              child: Text(
                "SIGN UP",
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverlayRight() {
    return Padding(
      padding: const EdgeInsets.all(
        40.0,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Hello Friend!",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(
            height: 16,
          ),
          Text(
            "Enter your personal details and start your journey with us",
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(
            height: 40,
          ),
          OutlinedButton(
            onPressed: toggleView,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(
                color: Colors.white,
                width: 2,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 48,
                vertical: 16,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  30,
                ),
              ),
            ),
            child: Text(
              "SIGN UP",
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverlayLeft() {
    return Padding(
      padding: const EdgeInsets.all(
        40.0,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Welcome Back!",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(
            height: 16,
          ),
          Text(
            "To keep connected with us please login with your personal info",
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(
            height: 40,
          ),
          OutlinedButton(
            onPressed: toggleView,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(
                color: Colors.white,
                width: 2,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 48,
                vertical: 16,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  30,
                ),
              ),
            ),
            child: Text(
              "LOGIN",
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialIcons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildAssetIcon(
          'assets/icons/gikon.webp',
          onTap: _signInWithGoogle,
        ),
        const SizedBox(
          width: 16,
        ),
        _buildAssetIcon(
          'assets/icons/mikon.webp',
          onTap: _signInWithFacebook,
        ),
        const SizedBox(
          width: 16,
        ),
        _buildAssetIcon(
          'assets/icons/xikon.webp',
          onTap: _signInWithTwitter,
        ),
      ],
    );
  }

  Widget _buildAssetIcon(
    String assetPath, {
    VoidCallback? onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white24,
            ),
          ),
          child: Center(
            child: Image.asset(
              assetPath,
              width: 18,
              height: 18,
              color: Colors.white,
              errorBuilder:
                  (
                    context,
                    error,
                    stackTrace,
                  ) => const Icon(
                    Icons.broken_image,
                    color: Colors.white54,
                    size: 18,
                  ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    IconData icon,
    String hint, {
    TextEditingController? controller,
    bool isObscure = false,
    bool isPassword = false,
    VoidCallback? onTogglePassword,
    String? Function(
      String?,
    )?
    validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isObscure,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      style: GoogleFonts.montserrat(
        color: Colors.white,
        fontSize: 15,
      ),
      validator: validator,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white.withOpacity(
          0.05,
        ),
        prefixIcon: Icon(
          icon,
          color: Colors.white54,
          size: 22,
        ),
        // Tambahkan Ikon Mata jika ini adalah form password
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  isObscure
                      ? Icons.visibility_off
                      : Icons.visibility,
                  color: Colors.white54,
                  size: 20,
                ),
                onPressed: onTogglePassword,
                splashRadius: 20,
              )
            : null,
        hintText: hint,
        hintStyle: GoogleFonts.montserrat(
          color: Colors.white38,
          fontSize: 15,
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 20,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            8,
          ),
          borderSide: const BorderSide(
            color: Colors.white12,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            8,
          ),
          borderSide: const BorderSide(
            color: Colors.white12,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            8,
          ),
          borderSide: const BorderSide(
            color: Color.fromARGB(
              255,
              232,
              139,
              0,
            ),
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            8,
          ),
          borderSide: const BorderSide(
            color: Colors.redAccent,
          ),
        ),
        errorStyle: GoogleFonts.montserrat(
          color: Colors.redAccent,
          fontSize: 12,
        ),
      ),
    );
  }
}
