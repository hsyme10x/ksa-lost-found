import 'package:flutter/material.dart';
import 'package:pingo/main.dart';
import 'package:pingo/services/api.dart';
import 'package:pingo/services/token.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/theme/components/index.dart';
import 'package:pingo/widgets/snack_bar.dart';

class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key});

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  
  bool _isLoading = false;
  String? _serverError;

  void _resetServerError() {
    if (_serverError != null) {
      setState(() {
        _serverError = null;
      });
      _formKey.currentState?.validate();
    }
  }

  Future<void> _handleDelete() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final result = await fetchData(
        method: 'POST',
        path: '/delete-account',
        body: {'password': _passwordController.text},
      );

      if (!mounted) return;

      if (result['success'] == true) {
        Navigator.pop(context);
        AppSnackBar.showSuccess(context, context.l10n.deleteAccountSuccess);
        AuthHelper.handleLogout(context);
      } else {
        final String errorMessage = result['message'] ?? result.toString();
        
        if (errorMessage.contains('일치하지')) {
          setState(() {
            _serverError = context.l10n.passwordNotMatch;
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
    return AlertDialog(
      backgroundColor: context.myColors.bgMain,
      title: Text(context.l10n.deleteAccount),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.deleteAccountWarning,
              style: TextStyle(color: context.myColors.textMain),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              enabled: !_isLoading,
              decoration: AppTextInputTheme.decoration(context).copyWith(
                labelText: context.l10n.password,
                prefixIcon: const Icon(Icons.lock_outline),
              ),
              onChanged: (_) => _resetServerError(),
              validator: (value) {
                if (value == null || value.isEmpty) return context.l10n.passwordEmpty;
                if (_serverError != null) return _serverError; // 서버 에러 표시
                return null;
              },
              onFieldSubmitted: (_) => _handleDelete(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          style: AppButtonTheme.subBtn(context),
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        ElevatedButton(
          style: AppButtonTheme.subBtnRed(context),
          onPressed: _isLoading ? null : _handleDelete,
          child: _isLoading 
            ? const SizedBox(
                width: 20, 
                height: 20, 
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Text(
                context.l10n.confirm, 
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
              ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }
}