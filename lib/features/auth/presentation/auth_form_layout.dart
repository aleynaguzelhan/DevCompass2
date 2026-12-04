import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/content_frame.dart';
import '../../../core/widgets/icon_tile.dart';

/// Giriş ve kayıt ekranlarının ortak düzeni.
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.form,
    required this.footer,
  });

  final String title;
  final String subtitle;
  final Widget form;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ContentFrame(
              maxWidth: AppSizes.maxFormWidth,
              child: Column(
                children: [
                  const IconTile(icon: Icons.explore, size: 56),
                  const SizedBox(height: AppSpacing.lg),
                  Text(title, style: text.headlineSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle,
                    style: text.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: form,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  footer,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Formun üstünde gösterilen hata veya bilgi kutusu.
class AuthBanner extends StatelessWidget {
  const AuthBanner({
    super.key,
    required this.message,
    this.tone = AppTone.error,
  });

  final String message;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: AppSpacing.lg),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: tone.background(context),
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
        child: Text(message, style: TextStyle(color: tone.foreground(context))),
      ),
    );
  }
}

/// Yüklenirken tıklanamayan ve gösterge çıkaran ana buton.
class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                semanticsLabel: 'Yükleniyor',
              ),
            )
          : Text(label),
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.validator,
    required this.onSubmitted,
    required this.enabled,
    this.errorText,
    this.autofillHint = AutofillHints.password,
  });

  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final VoidCallback onSubmitted;
  final bool enabled;
  final String? errorText;
  final String autofillHint;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      obscureText: _hidden,
      autofillHints: [widget.autofillHint],
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => widget.onSubmitted(),
      validator: widget.validator,
      decoration: InputDecoration(
        labelText: 'Şifre',
        errorText: widget.errorText,
        suffixIcon: IconButton(
          tooltip: _hidden ? 'Şifreyi göster' : 'Şifreyi gizle',
          icon: Icon(
            _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
    );
  }
}
