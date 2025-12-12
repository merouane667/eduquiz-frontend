// lib/src/features/auth/register_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'auth_service.dart';
import '../../shared/ui/rounded_button.dart';
import '../../shared/theme/app_theme.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  String _email = '';
  String _password = '';
  String _name = '';
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() {
      _loading = true;
      _error = null;
    });
    final auth = ref.read(authServiceProvider);
    final ok = await auth.register(username: _name.trim(), email: _email.trim(), password: _password);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      // Après la création de compte on redirige maintenant vers la page de login
      GoRouter.of(context).go('/login');
    } else {
      setState(() => _error = 'Échec de l\'inscription');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.light();
    return Theme(
      data: theme,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Inscription'),
          // Ajout d'un bouton retour vers la landing page ('/')
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              GoRouter.of(context).go('/');
            },
            tooltip: 'Retour',
          ),
        ),
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  Form(
                    key: _formKey,
                    child: Column(children: [
                      TextFormField(
                        decoration: const InputDecoration(labelText: 'Nom complet'),
                        onSaved: (v) => _name = v ?? '',
                        validator: (v) => (v == null || v.isEmpty) ? 'Entrez votre nom' : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(labelText: 'Email'),
                        keyboardType: TextInputType.emailAddress,
                        onSaved: (v) => _email = v ?? '',
                        validator: (v) => (v == null || v.isEmpty) ? 'Veuillez entrer votre email' : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(labelText: 'Mot de passe'),
                        obscureText: true,
                        onSaved: (v) => _password = v ?? '',
                        validator: (v) => (v == null || v.length < 4) ? 'Mot de passe trop court' : null,
                      ),
                      const SizedBox(height: 16),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                        ),
                      RoundedButton(
                        onPressed: _loading ? () {} : _submit,
                        label: 'Créer un compte',
                      ),
                      const SizedBox(height: 12),
                      // Lien vers la page de connexion si l'utilisateur veut se connecter
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () => GoRouter.of(context).go('/login'),
                            child: const Text('déjà un compte? Connexion'),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () => GoRouter.of(context).go('/'),
                            child: const Text('Retour'),
                          ),
                        ],
                      ),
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