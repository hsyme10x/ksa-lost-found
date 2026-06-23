import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pingo/main.dart';
import 'package:pingo/services/api.dart';
import 'package:pingo/theme/components/index.dart';
import 'package:pingo/widgets/snack_bar.dart';

class ChangePasswordSheet extends StatefulWidget {
  const ChangePasswordSheet({super.key});

  @override
  State<ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  bool _isObscure = true;

  String? _serverChangeError;

  void _resetServerError() {
    if (_serverChangeError != null) {
      setState(() {
        _serverChangeError = null;
      });
      _formKey.currentState?.validate();
    }
  }

  Future<void> _handleChangePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final result = await fetchData(
        method: 'POST',
        path: '/profile/change-password',
        body: {
          'current_password': _currentPasswordController.text,
          'new_password': _newPasswordController.text,
        },
      );

      if (!mounted) return;
      
      if (result['success']) {
        AppSnackBar.showSuccess(context, context.l10n.passwordChangedSuccessfully);
        Navigator.pop(context);
      } else {
        final String errorMessage = result['message'] ?? '';
        if (errorMessage.contains('일치하지')) {
          setState(() {
            _serverChangeError = context.l10n.changePasswordError;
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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.changePassword,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // ======================= 현재 비밀번호
              TextFormField(
                controller: _currentPasswordController,
                obscureText: _isObscure,
                decoration: AppTextInputTheme.decoration(context).copyWith(
                  labelText: context.l10n.currentPassword,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _isObscure = !_isObscure),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return context.l10n.passwordEmpty;
                  if (_serverChangeError != null) return _serverChangeError;
                  return null;
                },
                onChanged: (value) => _resetServerError(),
              ),
              const SizedBox(height: 16),

              // ======================= 새 비밀번호
              TextFormField(
                controller: _newPasswordController,
                obscureText: _isObscure,
                decoration: AppTextInputTheme.decoration(context).copyWith(
                  labelText: context.l10n.newPassword,
                  prefixIcon: const Icon(Icons.lock_reset),
                  suffixIcon: IconButton(
                    icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _isObscure = !_isObscure),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return context.l10n.passwordEmpty;
                  if (value.length < 6) return context.l10n.passwordLengthError;
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // ======================= 새 비밀번호 확인
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _isObscure,
                decoration: AppTextInputTheme.decoration(context).copyWith(
                  labelText: context.l10n.confirmNewPassword,
                  prefixIcon: const Icon(Icons.check_circle_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _isObscure = !_isObscure),
                  ),
                ),
                validator: (value) {
                  if (value != _newPasswordController.text) return context.l10n.passwordNotMatch;
                  return null;
                },
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                style: AppButtonTheme.primaryBtn(context),
                onPressed: _isLoading ? null : _handleChangePassword,
                child: _isLoading 
                  ? const SizedBox(
                      width: 20, 
                      height: 20, 
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                    )
                  : Text(context.l10n.confirm, style: const TextStyle(fontSize: 18)),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}