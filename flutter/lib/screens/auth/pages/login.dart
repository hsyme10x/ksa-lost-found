import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/theme/components/index.dart';
import 'package:pingo/theme/values.dart';
import 'package:pingo/services/api.dart';
import 'package:pingo/widgets/snack_bar.dart';
import 'package:pingo/main.dart';
import 'package:pingo/widgets/lang_selector.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  String? _serverLoginError;

  // ============================================ api

  Future<void> _handleLogin(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final result = await fetchData(
        method: 'POST',
        path: '/login',
        body: {
          'username': _usernameController.text,
          'password': _passwordController.text,
        },
      );

      if (!mounted) return;

      if (result['success']) {

        // --------------------------------------------
        
        if (result['token'] != null) {
          final storage = const FlutterSecureStorage();
          await storage.write(key: 'jwt_token', value: result['token']);
          
          if (!mounted) return;
          Navigator.pushReplacementNamed(context, '/home');
        }

        // --------------------------------------------
        
      } else {
        if (!mounted) return;

        final String errorMessage = result['message'] ?? result.toString();
        if (errorMessage.contains('일치하지 않습니다')) { 
          setState(() {
            _serverLoginError = context.l10n.loginError;
          });
          _formKey.currentState!.validate();
        } else if (errorMessage.contains('이메일 인증')){
          setState(() {
            _serverLoginError = context.l10n.verificationNeeded;
          });
          _formKey.currentState!.validate();
        } else {
          throw(errorMessage);
        }
      }      
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, 'Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ============================================ 이메일 다시 받기

  void _showResendConfirmDialog() {
    final colors = context.myColors;
    final _resendEmailController = TextEditingController(text: '${_usernameController.text}@ksa.hs.kr');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.bgMain,
        title: Text(context.l10n.resendVerification),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.enterResendEmail),
            const SizedBox(height: 10),
            TextField(
              controller: _resendEmailController,
              decoration: InputDecoration(labelText: context.l10n.email),
            ),
          ],
        ),
        actions: [
          TextButton(style: AppButtonTheme.subBtn(context), onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)),
          ElevatedButton(
            style: AppButtonTheme.subBtnPoint(context),
            onPressed: () {
              Navigator.pop(context);
              _handleResendVerification(_resendEmailController.text.trim());
            },
            child: Text(context.l10n.confirm),
          ),
        ],
      ),
    );
  }

  // ============================================ 재인증

  Future<void> _handleResendVerification(String email) async {
    setState(() => _isLoading = true);

    try {
      final result = await fetchData(
        method: 'POST',
        path: '/login/resend-verification',
        body: {
          'password': _passwordController.text,
          'student_number': _usernameController.text,
          'email': email,
        },
      );

      if (!mounted) return;

      if (result['success']) {
        AppSnackBar.showInfo(context, 'Success!');
        setState(() {
          _serverLoginError = null;
        });
      } else {
        AppSnackBar.showError(context, result['message'] ?? 'Resending failed.');
      }
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, 'Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ============================================ 컨트롤러

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ============================================ 에러 초기화

  void _resetServerError() {
    if (_serverLoginError != null) {
      setState(() {
        _serverLoginError = null;
      });
    }
  }

  // ============================================

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 40.0),
      child: Center( 
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppVal.p_lg, 
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: const LanguageSelector(),
                ),
                
                Padding(
                  padding: const EdgeInsets.only(bottom: AppVal.p_md),
                  child: Center(child: AppTextTheme.pageTitle(context, context.l10n.login)),
                ),
                
                // ==========================================

                // --------------------------------- 사용자 이름
                
                TextFormField(
                  controller: _usernameController,
                  decoration: AppTextInputTheme.decoration(context).copyWith(
                    labelText: context.l10n.studentId,
                    prefixIcon: const Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return context.l10n.studentIdEmpty;
                    }
                    if (_serverLoginError != null) {
                      return '';
                    }
                    return null;
                  },
                  onChanged: (value) => _resetServerError(),
                ),

                  // --------------------------------- 비밀번호
                
                TextFormField(
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible,
                  decoration: AppTextInputTheme.decoration(context).copyWith(
                    labelText: context.l10n.password,
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                        color: context.myColors.textMuted, 
                      ),
                      onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return context.l10n.passwordEmpty;
                    if (_serverLoginError != null) {
                      return _serverLoginError;
                    }
                    return null;
                  },
                  onChanged: (value) => _resetServerError(),
                ),

                // ==========================================

                  if (_serverLoginError == context.l10n.verificationNeeded)
                    TextButton.icon(
                      onPressed: _isLoading ? null : _showResendConfirmDialog,
                      icon: Icon(
                        Icons.email_outlined,
                        color: context.myColors.primary,
                      ),
                      label: Text(
                        context.l10n.resendVerification,
                      ),
                      style: AppButtonTheme.subBtnPoint(context)
                    ),

                // ==========================================

                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppVal.p_md),
                  child: ElevatedButton(
                    style: AppButtonTheme.primaryBtn(context),
                    onPressed: _isLoading 
                      ? null
                      : () => _handleLogin(context),
                    child: _isLoading 
                      ? const SizedBox(
                          width: 20, 
                          height: 20, 
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                        )
                      : Text(context.l10n.login, style: TextStyle(fontSize: 18)),
                  ),
                ),
                AppTextTheme.hyperLink(
                  context,
                  staticText: context.l10n.noAccount,
                  actionText: context.l10n.signup,
                  onPressed: () {
                    final tabController = DefaultTabController.of(context);
                    if (tabController != null) {
                      tabController.animateTo(1); 
                    }
                  }
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}