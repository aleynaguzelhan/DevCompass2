import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import 'auth_controller.dart';
import 'auth_form_layout.dart';
import 'auth_validators.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  ApiException? _error;

  @override
  void dispose() {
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
          .login(email: _email.text.trim(), password: _password.text);
    } on ApiException catch (error) {
      failure = error;
    } catch (_) {
      failure = const ApiException('Giriş yapılamadı. Lütfen tekrar dene.');
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final expired = auth is SignedOut && auth.sessionExpired;
    return AuthFormLayout(
      title: 'Tekrar hoş geldin',
      subtitle: 'CodeAtlas hesabınla giriş yap.',
      form: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              if (_error != null)
                AuthBanner(message: _error!.message)
              else if (expired)
                const AuthBanner(
                  message: 'Oturumunun süresi doldu. Yeniden giriş yap.',
                  tone: AppTone.orange,
                ),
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
                validator: AuthValidators.loginPassword,
                errorText: _error?.fieldErrors['sifre'],
                onSubmitted: _submit,
              ),
              const SizedBox(height: AppSpacing.xl),
              SubmitButton(
                label: 'Giriş Yap',
                loading: _loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
      footer: TextButton(
        onPressed: _loading ? null : () => context.go('/register'),
        child: const Text('Hesabın yok mu? Kayıt ol'),
      ),
    );
  }
}
