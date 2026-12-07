import 'package:flutter/material.dart';
import '../auth_service.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.role});
  final UserRole role;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  bool _showPassword = false;
  bool _loading = false;
  String? _error;

  bool get _isGov => widget.role == UserRole.government;

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;

  static final _emailRe = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  String? _email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Wajib diisi';
    if (!_emailRe.hasMatch(v.trim())) return 'Masukkan alamat email yang valid';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthService.signIn(email: _user.text, password: _pass.text, role: widget.role);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => HomeShell(role: widget.role)),
        (route) => false,
      );
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = 'Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgot() async {
    await showDialog(
      context: context,
      builder: (_) => _ResetDialog(initialEmail: _emailRe.hasMatch(_user.text.trim()) ? _user.text.trim() : ''),
    );
  }

  @override
  Widget build(BuildContext context) {
    final who = _isGov ? 'Pemerintah Daerah' : 'Pemadam Kebakaran';
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.white, Color(0xFFFFF4F0)],
            stops: [0, 0.55, 1],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const BrandHeader(compact: true),
                    const SizedBox(height: 16),
                    AppCard(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const BackLink(),
                            Text('Login $who',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(
                              _isGov
                                  ? 'Masuk untuk memantau seluruh wilayah'
                                  : 'Masuk untuk mengakses penanganan insiden',
                              style: const TextStyle(fontSize: 10, color: AppColors.muted),
                            ),
                            const SizedBox(height: 16),
                            FieldLabel(
                              'Email',
                              field: TextFormField(
                                controller: _user,
                                validator: _email,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.username],
                                style: const TextStyle(fontSize: 13),
                                decoration: fieldDecoration('nama@instansi.go.id', icon: Icons.mail_outline),
                              ),
                            ),
                            const SizedBox(height: 12),
                            FieldLabel(
                              'Kata sandi',
                              field: TextFormField(
                                controller: _pass,
                                validator: _required,
                                obscureText: !_showPassword,
                                autofillHints: const [AutofillHints.password],
                                style: const TextStyle(fontSize: 13),
                                decoration: fieldDecoration(
                                  'Masukkan kata sandi',
                                  icon: Icons.lock_outline,
                                  suffix: IconButton(
                                    icon: Icon(
                                      _showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                      size: 18,
                                    ),
                                    onPressed: () => setState(() => _showPassword = !_showPassword),
                                  ),
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _forgot,
                                child: const Text('Lupa kata sandi?',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.red)),
                              ),
                            ),
                            if (_error != null)
                              Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: const Color(0xFFFFEBE9), borderRadius: BorderRadius.circular(9)),
                                child: Text(_error!, style: const TextStyle(fontSize: 11, color: Color(0xFFC8271D), fontWeight: FontWeight.w600)),
                              ),
                            _loading
                                ? const SizedBox(height: 46, child: Center(child: CircularProgressIndicator()))
                                : PrimaryButton(label: 'Masuk', onPressed: _submit),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.bg,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.verified_user_outlined, size: 15, color: Color(0xFF6E7B86)),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      'Akun ${_isGov ? 'pemerintah daerah' : 'pemadam'} dibuat oleh administrator',
                                      style: const TextStyle(fontSize: 10, color: Color(0xFF6E7B86)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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

class _ResetDialog extends StatefulWidget {
  const _ResetDialog({required this.initialEmail});
  final String initialEmail;
  @override
  State<_ResetDialog> createState() => _ResetDialogState();
}

class _ResetDialogState extends State<_ResetDialog> {
  late final _ctrl = TextEditingController(text: widget.initialEmail);
  bool _sending = false, _sent = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _ctrl.text.trim();
    if (!RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(email)) {
      setState(() => _error = 'Masukkan alamat email yang valid');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await AuthService.sendReset(email);
      if (mounted) setState(() => _sent = true);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Atur ulang kata sandi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: _sent
            ? const Text(
                'Jika email tersebut terdaftar, tautan untuk mengatur ulang kata sandi sudah dikirim. '
                'Periksa kotak masuk dan folder spam. Jika tidak menerima email, hubungi administrator FireWatch.',
                style: TextStyle(fontSize: 13),
              )
            : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Masukkan email akun Anda. Tautan reset dikirim ke email tersebut.', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                const SizedBox(height: 12),
                TextField(
                  controller: _ctrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: fieldDecoration('nama@instansi.go.id', icon: Icons.mail_outline),
                ),
                if (_error != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_error!, style: const TextStyle(fontSize: 11, color: AppColors.red))),
              ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(_sent ? 'Tutup' : 'Batal')),
          if (!_sent) FilledButton(onPressed: _sending ? null : _send, style: FilledButton.styleFrom(backgroundColor: AppColors.red), child: Text(_sending ? 'Mengirim...' : 'Kirim tautan')),
        ],
      );
}
