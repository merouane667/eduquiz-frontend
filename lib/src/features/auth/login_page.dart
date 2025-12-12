// lib/src/features/auth/login_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/auth_service.dart';
import '../../shared/ui/rounded_button.dart';
import '../../shared/theme/app_theme.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  bool _isLogin = true;
  final _formKey = GlobalKey<FormState>();
  String _email = '', _password = '', _name = '';
  bool _loading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() {
      _loading = true;
    });
    final auth = ref.read(authServiceProvider);
    bool ok = false;
    if (_isLogin) {
      ok = await auth.login(email: _email.trim(), password: _password);
    } else {
      ok = await auth.register(username: _name.trim(), email: _email.trim(), password: _password);
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
    });
    if (ok) {
      // ignore: avoid_print
      print('LoginPage: login ok, navigating to /app/home');
      GoRouter.of(context).go('/app/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Authentification échouée')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connexion'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Retour',
          onPressed: () {
            // Navigate back to landing ('/') when pressing back on the login page
            GoRouter.of(context).go('/');
          },
        ),
      ),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    Expanded(
                      child: ToggleButtons(
                        isSelected: [_isLogin, !_isLogin],
                        onPressed: (i) {
                          setState(() => _isLogin = (i == 0));
                        },
                        borderRadius: BorderRadius.circular(40),
                        selectedColor: Colors.white,
                        fillColor: AppColors.accent,
                        color: AppColors.primary,
                        children: const [
                          Padding(padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8), child: Text('Connexion')),
                          Padding(padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8), child: Text('Inscription')),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(onPressed: () {/* dark toggle */}, icon: const Icon(Icons.nightlight_round))
                  ]),
                  const SizedBox(height: 12),
                  Form(
                    key: _formKey,
                    child: Column(children: [
                      if (!_isLogin)
                        TextFormField(
                          decoration: const InputDecoration(prefixIcon: Icon(Icons.person), hintText: 'Nom complet'),
                          onSaved: (v) => _name = v ?? '',
                          validator: (v) => (!_isLogin && (v == null || v.isEmpty)) ? 'Entrez votre nom' : null,
                        ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(prefixIcon: Icon(Icons.email), hintText: 'Email'),
                        keyboardType: TextInputType.emailAddress,
                        onSaved: (v) => _email = v ?? '',
                        validator: (v) => (v == null || v.isEmpty) ? 'Entrez votre email' : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(prefixIcon: Icon(Icons.lock), hintText: 'Mot de passe'),
                        obscureText: true,
                        onSaved: (v) => _password = v ?? '',
                        validator: (v) => (v == null || v.length < 4) ? 'Mot de passe trop court' : null,
                      ),
                      const SizedBox(height: 12),
                      Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: () {}, child: const Text('Mot de passe oublié?'))),
                      const SizedBox(height: 6),
                      RoundedButton(label: _isLogin ? 'Connexion' : 'Inscription', onPressed: _loading ? () {} : _submit),
                      const SizedBox(height: 8),
                      RoundedButton(label: _isLogin ? 'Inscription' : 'Connexion', onPressed: () {
                        setState(() => _isLogin = !_isLogin);
                      }, style: RoundedButtonStyle.outline),
                    ]),
                  )
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}