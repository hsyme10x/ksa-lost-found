import 'package:flutter/material.dart';
import 'package:pingo/main.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/theme/components/index.dart';
import 'package:pingo/theme/values.dart';
import 'package:pingo/services/api.dart';
import 'package:pingo/widgets/snack_bar.dart';
import 'package:pingo/widgets/lang_selector.dart';
import 'package:flutter/gestures.dart';
import 'package:pingo/services/launch_url.dart';


class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  bool _isPasswordVisible = false;
  bool _isLoading = false;

  bool _isTermsAgreed = false;
  bool _isPrivacyAgreed = false;
  bool _isAgeAgreed = false;
  bool get _canSubmit => _isTermsAgreed && _isPrivacyAgreed && _isAgeAgreed && !_isLoading;

  String? extractedStudentNum;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nameController = TextEditingController();

  String? _serverEmailError;

  // ============================================ api

  Future<void> sendVerifcation(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final extractedStudentNum = email.split('@')[0];

    try {
      final result = await fetchData(
        method: 'POST',
        path: '/signup-request',
        body: {
          'student_number': extractedStudentNum,
          'email': email,
          'password': _passwordController.text,
          'name': _nameController.text,
        },
      );

      if (!mounted) return;
      
      // --------------------------------------------

      if (result['success']) {
        final tabController = DefaultTabController.of(context);
        _showEmailSentDialog(_emailController.text, tabController);
      } else {
        if (!mounted) return;

        final String errorMessage = result['message'] ?? result.toString();
        
        if (errorMessage.contains('이미 가입')) { 
          setState(() {
            _serverEmailError = context.l10n.accountAlreadyExists;
          });
          _formKey.currentState!.validate(); 
        } else {
          throw errorMessage;
        }
      }
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, 'Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ============================================ 성공 다이얼로그

  void _showEmailSentDialog(String email, TabController tabController) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.signupVerificationMailSent),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.signupVerificationMailText(email)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppVal.p_md),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: AppButtonTheme.primaryBtn(context),
                onPressed: () {
                  Navigator.pop(context);
                  
                  if (tabController != null) {
                    tabController.animateTo(0);
                  }
                },
                child: Text(context.l10n.confirm),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ============================================ 에러 초기화

  void _onEmailChanged(String value) {
    if (_serverEmailError != null) {
      setState(() {
        _serverEmailError = null;
      });
    }
  }

  // ============================================

  @override
  Widget build(BuildContext context) {
    final String mode = Theme.of(context).brightness == Brightness.dark ? 'dark' : 'light';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 40.0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppVal.p_md, 
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: const LanguageSelector(),
                ),

                Padding(
                  padding: const EdgeInsets.only(bottom: AppVal.p_md),
                  child: Center(child: AppTextTheme.pageTitle(context, context.l10n.signup)),
                ),
                
                // ==========================================

                // 이메일
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: AppTextInputTheme.decoration(context).copyWith(
                    labelText: context.l10n.email,
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    if (value == null || !value.endsWith('@ksa.hs.kr')) return context.l10n.emailInvalidDomainError; // TODO: 개발할 때만 이렇게
                    if (_serverEmailError != null) return _serverEmailError;
                    return null;
                  },
                  onChanged: _onEmailChanged,
                ),

                // 비번
                TextFormField(
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible,
                  decoration: AppTextInputTheme.decoration(context).copyWith(
                    labelText: context.l10n.password,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                        color: context.myColors.textMuted, 
                      ),
                      onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                    ),
                  ),
                  validator: (value) {
                    if (value != null && value.length < 6) return context.l10n.passwordLengthError;
                    return null;
                  },
                ),

                // 비번 확인
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: !_isPasswordVisible,
                  decoration: AppTextInputTheme.decoration(context).copyWith(
                    labelText: context.l10n.passwordConfirm,
                    prefixIcon: const Icon(Icons.lock_reset),
                  ),
                  validator: (value) {
                    if (value != _passwordController.text) return context.l10n.passwordNotMatch;
                    return null;
                  },
                ),
                
                // 이름
                TextFormField(
                  controller: _nameController,
                  keyboardType: TextInputType.text,
                  decoration: AppTextInputTheme.decoration(context).copyWith(
                    labelText: context.l10n.realName,
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return context.l10n.nameEmpty;
                    return null;
                  },
                ),

                // ==========================================

                const SizedBox(height: 10),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildSimpleCheckboxRow(
                      context,
                      title: context.l10n.ageConfirmation,
                      value: _isAgeAgreed,
                      onChanged: (val) => setState(() => _isAgeAgreed = val!),
                    ),
                    _buildCheckboxRow(
                      context,
                      title: context.l10n.agreeTermsOfService,
                      value: _isTermsAgreed,
                      onChanged: (val) => setState(() => _isTermsAgreed = val!),
                      url: 'https://jwp.db.or.kr/terms?lang=${Localizations.localeOf(context).languageCode}&mode=$mode',
                    ),
                    _buildCheckboxRow(
                      context,
                      title: context.l10n.agreePrivacyPolicy,
                      value: _isPrivacyAgreed,
                      onChanged: (val) => setState(() => _isPrivacyAgreed = val!),
                      url: 'https://jwp.db.or.kr/privacy?lang=${Localizations.localeOf(context).languageCode}&mode=$mode',
                    ),
                    
                  ],
                ),

                // ==========================================

                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppVal.p_md),
                  child: ElevatedButton(
                    style: AppButtonTheme.primaryBtn(context),
                    onPressed: !_canSubmit 
                      ? null
                      : () => sendVerifcation(context),
                    child: _isLoading 
                      ? const SizedBox(
                          width: 20, 
                          height: 20, 
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                        )
                      : Text(context.l10n.signup, style: TextStyle(fontSize: 18)),
                  ),
                ),

                // ==========================================
                
                AppTextTheme.hyperLink(
                  context,
                  staticText: context.l10n.hasAccount,
                  actionText: context.l10n.login,
                  onPressed: () {
                    final tabController = DefaultTabController.of(context);
                    if (tabController != null) {
                      tabController.animateTo(0); 
                    }
                  }
                ),

                // ==========================================

                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: TextStyle(
                          color: context.myColors.textMuted,
                          fontSize: 12,
                          height: 1.5,
                        ),
                        children: _buildTermsChildren(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<InlineSpan> _buildTermsChildren(BuildContext context) {
    final String langCode = Localizations.localeOf(context).languageCode;

    final String termsText = context.l10n.termsOfService;
    final String privacyText = context.l10n.privacyPolicy;
    final String mode = Theme.of(context).brightness == Brightness.dark ? 'dark' : 'light';
    
    if (langCode == 'ko') {
      return [
        const TextSpan(text: "회원가입을 할 경우, Pingo의 "),
        _linkSpan(context, termsText, () => launchURL('https://jwp.db.or.kr/terms?lang=$langCode&mode=$mode')),
        const TextSpan(text: "에 동의하고 "),
        _linkSpan(context, privacyText, () => launchURL('https://jwp.db.or.kr/privacy?lang=$langCode&mode=$mode')),
        const TextSpan(text: "을 확인한 것으로 간주됩니다."),
      ];
    } else {
      return [
        const TextSpan(text: "By signing up, you agree to Pingo's "),
        _linkSpan(context, termsText, () => launchURL('https://jwp.db.or.kr/terms?lang=$langCode&mode=$mode')),
        const TextSpan(text: " and acknowledge our "),
        _linkSpan(context, privacyText, () => launchURL('https://jwp.db.or.kr/privacy?lang=$langCode&mode=$mode')),
        const TextSpan(text: "."),
      ];
    }
  }

  TextSpan _linkSpan(BuildContext context, String text, VoidCallback onTap) {
    return TextSpan(
      text: text,
      style: TextStyle(
        decoration: TextDecoration.underline,
        fontWeight: FontWeight.bold,
        color: context.myColors.textMain,
      ),
      recognizer: TapGestureRecognizer()..onTap = onTap,
    );
  }

  Widget _buildSimpleCheckboxRow(
  BuildContext context, {
  required String title,
  required bool value,
  required ValueChanged<bool?> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          Transform.scale(
            scale: 0.85,
            child: SizedBox(
              width: 32,
              height: 32,
              child: Checkbox(
                value: value,
                onChanged: onChanged,
                activeColor: context.myColors.primary,
                checkColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
            ),
          ),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: context.myColors.textMain,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildCheckboxRow(
    BuildContext context, {
    required String title,
    required bool value,
    required ValueChanged<bool?> onChanged,
    required String url,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 0.0), 
        child: Row(
          children: [
            Transform.scale(
              scale: 0.85,
              child: SizedBox(
                width: 32,
                height: 32,
                child: Checkbox(
                  value: value,
                  onChanged: onChanged,
                  activeColor: context.myColors.primary,
                  checkColor: Colors.white,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ),
            ),
            
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: context.myColors.textMain,
                ),
              ),
            ),
            
            TextButton(
              onPressed: () => launchURL(url),
              style: TextButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.viewDetails,
                    style: TextStyle(
                      fontSize: 14, 
                      color: context.myColors.textMain,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 25,
                    color: context.myColors.textMain,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}