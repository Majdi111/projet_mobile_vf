import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  _SignInPageState createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final AuthController _authController = AuthController();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String userType = 'client';
  bool isLoading = false;
  String? errorMessage;
  bool _obscurePassword = true;
  late AnimationController _animationController;
  late AnimationController _emailFocusController;
  late AnimationController _passwordFocusController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 1200),
      vsync: this,
    );

    _emailFocusController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _passwordFocusController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailFocusController.dispose();
    _passwordFocusController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args['userType'] != null) {
      userType = args['userType'];
    }
  }

  Future<void> _handleSignIn() async {
    if (!_formKey.currentState!.validate()) return;

    final email = emailController.text.trim();
    final password = passwordController.text;
    
    debugPrint('🔐 Sign-in attempt: $email ($userType)');

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await _authController.signIn(
        email: email,
        password: password,
        userType: userType,
      );

      debugPrint('📱 Sign-in result: ${result['success']}');
      
      if (!mounted) return;

      if (result['success']) {
        debugPrint('✅ Sign-in successful for user: $email');
        if (result['userType'] == 'client') {
          Navigator.pushReplacementNamed(context, '/client-dashboard');
        } else {
          Navigator.pushReplacementNamed(context, '/provider-dashboard');
        }
      } else {
        final errorMsg = result['error'] ?? 'Invalid email or password. Please try again.';
        debugPrint('❌ Sign-in failed: $errorMsg');
        setState(() {
          isLoading = false;
          errorMessage = errorMsg;
        });
      }
    } catch (e) {
      debugPrint('⚠️ Exception during sign-in: $e');
      if (!mounted) return;
      setState(() {
        isLoading = false;
        errorMessage = 'An error occurred. Please check your connection and try again.';
      });
    }
  }

  void _showForgotPasswordDialog() {
    final emailResetController = TextEditingController();
    bool emailError = false;

    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            // Color scheme based on user type
            List<Color> dialogGradientColors = userType == 'client'
                ? [
                    Color(0xFF1a1a3e),
                    Color(0xFF16213e),
                    Color(0xFF0f3460),
                    Color(0xFF533483),
                  ]
                : [
                    Color(0xFF0a2e1f),
                    Color(0xFF0f3d2a),
                    Color(0xFF155a4d),
                    Color(0xFF1a7561),
                  ];

            return Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: dialogGradientColors,
                    stops: [0.0, 0.3, 0.6, 1.0],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 30,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(32),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Close button with Unified Hover
                      Align(
                        alignment: Alignment.topRight,
                        child: _HoverCloseButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Icon
                      Center(
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.25),
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Icons.lock_reset_rounded,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Title
                      Text(
                        'Reset Your Password',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 12),

                      // Subtitle
                      Text(
                        'Enter your email address and we\'ll send you a secure link to reset your password.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.8),
                          height: 1.5,
                          letterSpacing: 0.2,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 32),

                      // Email Field with Hover
                      MouseRegion(
                        cursor: SystemMouseCursors.text,
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 300),
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: emailError
                                    ? Colors.red.withOpacity(0.3)
                                    : Colors.transparent,
                                blurRadius: 16,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: TextFormField(
                            controller: emailResetController,
                            onChanged: (value) {
                              if (emailError && value.isNotEmpty) {
                                setDialogState(
                                    () => emailError = false);
                              }
                            },
                            decoration: InputDecoration(
                              hintText: 'Your Email Address',
                              hintStyle: TextStyle(
                                color: Colors.white
                                    .withOpacity(0.5),
                                letterSpacing: 0.2,
                              ),
                              filled: true,
                              fillColor:
                                  Colors.white.withOpacity(0.12),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: emailError
                                      ? Colors.red
                                          .withOpacity(0.6)
                                      : Colors.white
                                          .withOpacity(0.2),
                                ),
                              ),
                              enabledBorder:
                                  OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: emailError
                                      ? Colors.red
                                          .withOpacity(0.5)
                                      : Colors.white
                                          .withOpacity(0.15),
                                ),
                              ),
                              focusedBorder:
                                  OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: emailError
                                      ? Colors.red
                                          .withOpacity(0.8)
                                      : Colors.white
                                          .withOpacity(0.6),
                                  width: 2,
                                ),
                              ),
                              prefixIcon: Icon(
                                Icons.email_rounded,
                                color: Colors.white
                                    .withOpacity(0.7),
                                size: 20,
                              ),
                              suffixIcon: emailError
                                  ? Icon(
                                      Icons
                                          .error_outline_rounded,
                                      color: Colors.red[300],
                                      size: 20,
                                    )
                                  : null,
                            ),
                            style: TextStyle(
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                            keyboardType:
                                TextInputType.emailAddress,
                          ),
                        ),
                      ),

                      if (emailError)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: 12,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.12),
                              border: Border.all(
                                color: Colors.red
                                    .withOpacity(0.5),
                                width: 1.5,
                              ),
                              borderRadius:
                                  BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.red
                                      .withOpacity(0.08),
                                  blurRadius: 12,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  color: Colors.red[300],
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Please enter a valid email address',
                                    style: TextStyle(
                                      color: Colors.red[100],
                                      fontSize: 13,
                                      fontWeight:
                                          FontWeight.w500,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      const SizedBox(height: 28),
                      // Send Button with Unified Hover
                      _HoverButton(
                        userType: userType,
                        onPressed: () async {
                          final email = emailResetController
                              .text
                              .trim();
                          final emailRegex = RegExp(
                            r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                          );

                          if (email.isEmpty ||
                              !emailRegex.hasMatch(email)) {
                            setDialogState(
                                () => emailError = true);
                            return;
                          }

                          setDialogState(
                              () => emailError = false);

                          showDialog(
                            context: dialogContext,
                            barrierDismissible: false,
                            builder: (loadingContext) =>
                                Center(
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor:
                                    AlwaysStoppedAnimation<
                                        Color>(
                                  Colors.white,
                                ),
                              ),
                            ),
                          );

                          final result = await _authController
                              .resetPassword(
                                  email: email,
                                );

                                if (mounted) {
                                  Navigator.of(dialogContext)
                                      .pop();
                                }

                                if (mounted) {
                                  if (result['success']) {
                                    Navigator.of(dialogContext)
                                        .pop();
                                    emailResetController
                                        .dispose();

                                    // Color scheme for success dialog
                                    List<Color> successGradientColors = userType == 'client'
                                        ? [
                                            Color(0xFF1a1a3e),
                                            Color(0xFF16213e),
                                            Color(0xFF0f3460),
                                            Color(0xFF533483),
                                          ]
                                        : [
                                            Color(0xFF0a2e1f),
                                            Color(0xFF0f3d2a),
                                            Color(0xFF155a4d),
                                            Color(0xFF1a7561),
                                          ];

                                    showDialog(
                                      context: context,
                                      builder:
                                          (successContext) =>
                                              Dialog(
                                        backgroundColor:
                                            Colors
                                                .transparent,
                                        elevation: 0,
                                        child: Container(
                                          margin: const EdgeInsets
                                              .symmetric(
                                            horizontal: 20,
                                          ),
                                          decoration:
                                              BoxDecoration(
                                            gradient:
                                                LinearGradient(
                                              begin: Alignment
                                                  .topLeft,
                                              end: Alignment
                                                  .bottomRight,
                                              colors: successGradientColors,
                                              stops: [
                                                0.0,
                                                0.3,
                                                0.6,
                                                1.0
                                              ],
                                            ),
                                            borderRadius:
                                                BorderRadius
                                                    .circular(
                                                        28),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors
                                                    .black
                                                    .withOpacity(
                                                        0.4),
                                                blurRadius: 30,
                                                spreadRadius:
                                                    10,
                                              ),
                                            ],
                                          ),
                                          padding:
                                              const EdgeInsets
                                                  .all(32),
                                          child: Column(
                                            mainAxisSize:
                                                MainAxisSize
                                                    .min,
                                            children: [
                                              Icon(
                                                Icons
                                                    .check_circle_rounded,
                                                color: Colors
                                                    .green[300],
                                                size: 60,
                                              ),
                                              const SizedBox(
                                                height: 24,
                                              ),
                                              Text(
                                                'Email Sent Successfully!',
                                                style:
                                                    TextStyle(
                                                  fontSize: 22,
                                                  fontWeight:
                                                      FontWeight
                                                          .w800,
                                                  color: Colors
                                                      .white,
                                                  letterSpacing:
                                                      0.3,
                                                ),
                                                textAlign:
                                                    TextAlign
                                                        .center,
                                              ),
                                              const SizedBox(
                                                height: 12,
                                              ),
                                              Text(
                                                'Check your inbox for the password reset link.',
                                                style:
                                                    TextStyle(
                                                  fontSize: 14,
                                                  color: Colors
                                                      .white
                                                      .withOpacity(
                                                          0.8),
                                                  height: 1.5,
                                                  letterSpacing:
                                                      0.2,
                                                ),
                                                textAlign:
                                                    TextAlign
                                                        .center,
                                              ),
                                              const SizedBox(
                                                height: 24,
                                              ),
                                              _HoverButton(
                                                userType: userType,
                                                onPressed: () =>
                                                    Navigator.of(
                                                        successContext)
                                                        .pop(),
                                                child: Text(
                                                  'Back to Sign In',
                                                  style:
                                                      TextStyle(
                                                    fontSize: 18,
                                                    fontWeight:
                                                        FontWeight
                                                            .w800,
                                                    color: Colors.white,
                                                    letterSpacing:
                                                        0.6,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  } else {
                                    ScaffoldMessenger.of(
                                            context)
                                        .showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          result['error'] ??
                                              'Error sending reset email',
                                        ),
                                        backgroundColor:
                                            Colors.red,
                                        behavior:
                                            SnackBarBehavior
                                                .floating,
                                        shape:
                                            RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius
                                                  .circular(
                                                      12),
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                              child: Text(
                                'Send Reset Link',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.6,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isClient = userType == 'client';
    String title = isClient ? 'Client Sign In' : 'Provider Sign In';
    IconData icon = isClient ? Icons.person : Icons.business_center;

    // Color scheme based on user type
    List<Color> gradientColors = isClient
        ? [
            Color(0xFF1a1a3e),
            Color(0xFF16213e),
            Color(0xFF0f3460),
            Color(0xFF533483),
          ]
        : [
            Color(0xFF0a2e1f),
            Color(0xFF0f3d2a),
            Color(0xFF155a4d),
            Color(0xFF1a7561),
          ];

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
            stops: [0.0, 0.3, 0.6, 1.0],
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height - 56,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Back button with Hover Animation
                    Padding(
                      padding: EdgeInsets.only(top: 28, left: 0),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: _HoverBackButton(
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Icon
                    Center(
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.15),
                              Colors.white.withOpacity(0.08),
                            ],
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.35),
                            width: 2.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withOpacity(0.1),
                              blurRadius: 25,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Icon(
                          icon,
                          size: 50,
                          color: Colors.white.withOpacity(0.95),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Title
                    Text(
                      'Welcome Back',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.2,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 12),

                    // Subtitle
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.white.withOpacity(0.8),
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.6,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 48),

                    // Form Container
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.25),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 40,
                            spreadRadius: 10,
                          ),
                          BoxShadow(
                            color: Colors.white.withOpacity(0.08),
                            blurRadius: 20,
                            spreadRadius: -5,
                            offset: const Offset(0, -8),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(32),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            // Email Field with Hover Animation
                            MouseRegion(
                              cursor: SystemMouseCursors.text,
                              onEnter: (_) =>
                                  _emailFocusController.forward(),
                              onExit: (_) =>
                                  _emailFocusController.reverse(),
                              child: ScaleTransition(
                                scale: Tween<double>(
                                        begin: 1.0, end: 1.02)
                                    .animate(CurvedAnimation(
                                      parent:
                                          _emailFocusController,
                                      curve: Curves.easeOut,
                                    )),
                                child: AnimatedContainer(
                                  duration: Duration(
                                      milliseconds: 300),
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _emailFocusController
                                                    .value >
                                                0.5
                                            ? Colors.white
                                                .withOpacity(0.15)
                                            : Colors.transparent,
                                        blurRadius: 20,
                                        spreadRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: TextFormField(
                                    controller:
                                        emailController,
                                    decoration:
                                        InputDecoration(
                                      hintText:
                                          'Email Address',
                                      hintStyle:
                                          TextStyle(
                                        color: Colors
                                            .white
                                            .withOpacity(0.5),
                                        letterSpacing: 0.3,
                                      ),
                                      filled: true,
                                      fillColor: Colors
                                          .white
                                          .withOpacity(0.1),
                                      border:
                                          OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius
                                                .circular(16),
                                        borderSide:
                                            BorderSide(
                                          color: Colors
                                              .white
                                              .withOpacity(
                                                  0.2),
                                        ),
                                      ),
                                      enabledBorder:
                                          OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius
                                                .circular(16),
                                        borderSide:
                                            BorderSide(
                                          color: Colors
                                              .white
                                              .withOpacity(
                                                  0.15),
                                        ),
                                      ),
                                      focusedBorder:
                                          OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius
                                                .circular(16),
                                        borderSide:
                                            BorderSide(
                                          color: Colors
                                              .white
                                              .withOpacity(
                                                  0.6),
                                          width: 2,
                                        ),
                                      ),
                                      prefixIcon: Icon(
                                        Icons.email_rounded,
                                        color: Colors.white
                                            .withOpacity(0.7),
                                        size: 20,
                                      ),
                                    ),
                                    style: TextStyle(
                                      color: Colors.white,
                                      letterSpacing: 0.3,
                                    ),
                                    keyboardType:
                                        TextInputType
                                            .emailAddress,
                                    validator: (value) =>
                                        value?.isEmpty ?? true
                                            ? 'Please enter your email'
                                            : null,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Password Field with Hover Animation
                            MouseRegion(
                              cursor: SystemMouseCursors.text,
                              onEnter: (_) =>
                                  _passwordFocusController
                                      .forward(),
                              onExit: (_) =>
                                  _passwordFocusController
                                      .reverse(),
                              child: ScaleTransition(
                                scale: Tween<double>(
                                        begin: 1.0, end: 1.02)
                                    .animate(CurvedAnimation(
                                      parent:
                                          _passwordFocusController,
                                      curve: Curves.easeOut,
                                    )),
                                child: AnimatedContainer(
                                  duration: Duration(
                                      milliseconds: 300),
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _passwordFocusController
                                                    .value >
                                                0.5
                                            ? Colors.white
                                                .withOpacity(0.15)
                                            : Colors.transparent,
                                        blurRadius: 20,
                                        spreadRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: TextFormField(
                                    controller:
                                        passwordController,
                              decoration: InputDecoration(
                                hintText: 'Password',
                                hintStyle: TextStyle(
                                  color: Colors.white
                                      .withOpacity(0.5),
                                  letterSpacing: 0.3,
                                ),
                                filled: true,
                                fillColor: Colors.white
                                    .withOpacity(0.1),
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: Colors.white
                                        .withOpacity(0.2),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: Colors.white
                                        .withOpacity(0.15),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: Colors.white
                                        .withOpacity(0.6),
                                    width: 2,
                                  ),
                                ),
                                prefixIcon: Icon(
                                  Icons.lock_rounded,
                                  color: Colors.white
                                      .withOpacity(0.7),
                                  size: 20,
                                ),
                                suffixIcon: MouseRegion(
                                  cursor:
                                      SystemMouseCursors.click,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _obscurePassword =
                                            !_obscurePassword;
                                      });
                                    },
                                    child: Icon(
                                      _obscurePassword
                                          ? Icons
                                              .visibility_off_rounded
                                          : Icons.visibility_rounded,
                                      color: Colors.white
                                          .withOpacity(0.7),
                                      size: 20,
                                    ),
                                  ),
                                ),
                                    ),
                                    style: TextStyle(
                                      color: Colors.white,
                                      letterSpacing: 0.3,
                                    ),
                                    obscureText:
                                        _obscurePassword,
                                    validator: (value) =>
                                        value?.isEmpty ?? true
                                            ? 'Please enter your password'
                                            : null,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Forgot Password with Unified Hover
                    Align(
                      alignment: Alignment.centerRight,
                      child: _HoverTextButton(
                        onPressed: _showForgotPasswordDialog,
                        label: 'Forgot Password?',
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Error Message
                    if (errorMessage != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.12),
                          border: Border.all(
                            color: Colors.red.withOpacity(0.5),
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.08),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              color: Colors.red[300],
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                errorMessage!,
                                style: TextStyle(
                                  color: Colors.red[100],
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Sign In Button with Unified Hover Animation
                    _HoverButton(
                      onPressed: isLoading ? null : _handleSignIn,
                      userType: userType,
                      child: isLoading
                          ? SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Sign In',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ],
                            ),
                    ),

                    const SizedBox(height: 28),

                    // Sign Up Link
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: TextStyle(
                            color: Colors.white
                                .withOpacity(0.8),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.3,
                          ),
                        ),
                        MouseRegion(
                          cursor:
                              SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () {
                              Navigator
                                  .pushReplacementNamed(
                                context,
                                '/sign-up',
                                arguments: {
                                  'userType': userType
                                },
                              );
                            },
                            child: Container(
                              padding:
                                  const EdgeInsets
                                      .symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              child: Text(
                                'Sign Up',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight:
                                      FontWeight.w900,
                                  fontSize: 14,
                                  decoration:
                                      TextDecoration
                                          .underline,
                                  decorationColor: Colors
                                      .white
                                      .withOpacity(0.9),
                                  decorationThickness:
                                      2.5,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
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
    );
  }
}

// Reusable Hover Button Widget
class _HoverButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final String userType;

  const _HoverButton({
    required this.onPressed,
    required this.child,
    this.userType = 'client',
  });

  @override
  State<_HoverButton> createState() => _HoverButtonState();
}

class _HoverButtonState extends State<_HoverButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05)
        .animate(
      CurvedAnimation(
        parent: _hoverController,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isClient = widget.userType == 'client';
    final buttonColor = isClient ? Color(0xFF1e1e3f) : Color(0xFF0a4d3c);
    final borderColor = isClient ? Colors.white.withOpacity(0.3) : Color(0xFF1a9d6f).withOpacity(0.5);
    
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _hoverController.forward(),
      onExit: (_) => _hoverController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Center(
          child: SizedBox(
            height: 52,
            width: 200,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                color: buttonColor,
                border: Border.all(
                  color: borderColor,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: buttonColor.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: widget.onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Reusable Hover Text Button Widget
class _HoverTextButton extends StatefulWidget {
  final VoidCallback onPressed;
  final String label;

  const _HoverTextButton({
    required this.onPressed,
    required this.label,
  });

  @override
  State<_HoverTextButton> createState() => _HoverTextButtonState();
}

class _HoverTextButtonState extends State<_HoverTextButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08)
        .animate(
      CurvedAnimation(
        parent: _hoverController,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _hoverController.forward(),
      onExit: (_) => _hoverController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: TextButton(
          onPressed: widget.onPressed,
          style: TextButton.styleFrom(
            overlayColor: Colors.white.withOpacity(0.1),
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w600,
              fontSize: 14,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ),
    );
  }
}

// Reusable Hover Close Button Widget
class _HoverCloseButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _HoverCloseButton({
    required this.onPressed,
  });

  @override
  State<_HoverCloseButton> createState() => _HoverCloseButtonState();
}

class _HoverCloseButtonState extends State<_HoverCloseButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.06)
        .animate(
      CurvedAnimation(
        parent: _hoverController,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _hoverController.forward(),
      onExit: (_) => _hoverController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: GestureDetector(
          onTap: widget.onPressed,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Icon(
              Icons.close,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

// Reusable Hover Back Button Widget
class _HoverBackButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _HoverBackButton({
    required this.onPressed,
  });

  @override
  State<_HoverBackButton> createState() => _HoverBackButtonState();
}

class _HoverBackButtonState extends State<_HoverBackButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1)
        .animate(
      CurvedAnimation(
        parent: _hoverController,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _hoverController.forward(),
      onExit: (_) => _hoverController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: GestureDetector(
          onTap: widget.onPressed,
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.18),
                  Colors.white.withOpacity(0.08),
                ],
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.4),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF3B82F6).withOpacity(0.25),
                  blurRadius: 16,
                  spreadRadius: 3,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}
