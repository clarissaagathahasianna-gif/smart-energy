import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../services/auth_service.dart';
import '../../services/error_message.dart';
import '../../widgets/snackbar.dart';
import '../main_shell.dart';
import 'auth_layout.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final bool hasSession;
    try {
      final res = await AuthService().register(_email.text, _password.text);
      hasSession = res.session != null;
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSnack(context, errorMessage(e), error: true);
      return;
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (hasSession) {
      // Konfirmasi email nonaktif: akun langsung aktif dan sudah login.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (_) => false,
      );
      showSnackOn(messenger, 'Akun berhasil dibuat');
    } else {
      // Jika suatu saat konfirmasi email diaktifkan di Supabase.
      Navigator.of(context).pop();
      showSnackOn(messenger, 'Akun dibuat. Cek email untuk konfirmasi');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Buat akun',
      subtitle: 'Catatanmu hanya bisa dilihat dari akun ini',
      form: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: Validators.email,
            ),
            const SizedBox(height: Gap.md),
            TextFormField(
              controller: _password,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Kata sandi',
                helperText: 'Minimal 6 karakter',
                // ExcludeFocus: tombol "Next" di keyboard langsung lompat ke
                // kolom berikutnya, tidak berhenti di ikon mata.
                suffixIcon: ExcludeFocus(
                  child: IconButton(
                    tooltip: _obscure ? 'Tampilkan' : 'Sembunyikan',
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              validator: Validators.password,
            ),
            const SizedBox(height: Gap.md),
            TextFormField(
              controller: _confirm,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(labelText: 'Ulangi kata sandi'),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Ulangi kata sandi';
                if (v != _password.text) return 'Kata sandi tidak sama';
                return null;
              },
            ),
            const SizedBox(height: Gap.xl),
            FilledButton(
              onPressed: _loading ? null : _submit,
              child: ButtonLabel('Daftar', loading: _loading),
            ),
          ],
        ),
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Sudah punya akun?',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Masuk'),
          ),
        ],
      ),
    );
  }
}
