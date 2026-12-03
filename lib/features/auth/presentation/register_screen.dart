import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import 'auth_controller.dart';
import 'auth_form_layout.dart';
import 'auth_validators.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  ApiException? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    ApiException? failure;
    try {
      await ref
          .read(authControllerProvider.notifier)
          .register(
            name: _name.text.trim(),
            email: _email.text.trim(),
            password: _password.text,
          );
    } on ApiException catch (error) {
      failure = error;
    } catch (_) {
      failure = const ApiException('Kayıt olunamadı. Lütfen tekrar dene.');
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      title: 'Hesap oluştur',
      subtitle: 'Öğrenme yolculuğuna CodeAtlas ile başla.',
      form: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              if (_error != null) AuthBanner(message: _error!.message),
              TextFormField(
                controller: _name,
                enabled: !_loading,
                autofillHints: const [AutofillHints.name],
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: AuthValidators.name,
                decoration: InputDecoration(
                  labelText: 'Ad',
                  errorText: _error?.fieldErrors['ad'],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _email,
                enabled: !_loading,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                validator: AuthValidators.email,
                decoration: InputDecoration(
                  labelText: 'E-posta',
                  errorText: _error?.fieldErrors['eposta'],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PasswordField(
                controller: _password,
                enabled: !_loading,
                autofillHint: AutofillHints.newPassword,
                validator: AuthValidators.newPassword,
                errorText: _error?.fieldErrors['sifre'],
                onSubmitted: _submit,
              ),
              const SizedBox(height: AppSpacing.xl),
              SubmitButton(
                label: 'Kayıt Ol',
                loading: _loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
      footer: TextButton(
        onPressed: _loading ? null : () => context.go('/login'),
        child: const Text('Zaten hesabın var mı? Giriş yap'),
      ),
    );
  }
}
