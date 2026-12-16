import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../data/shop_state.dart';
import '../services/api_service.dart';
import '../widgets/primary_button.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  int _selectedSegment = 0; // 0 = Connexion, 1 = Inscription
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    final name = _nameCtrl.text.trim();

    if (email.isEmpty || password.isEmpty || (_selectedSegment == 1 && name.isEmpty)) {
      showToast(
        context,
        'Veuillez remplir tous les champs',
        icon: CupertinoIcons.exclamationmark_circle_fill,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (_selectedSegment == 0) {
        // Connexion (Login)
        final user = await ApiService.login(email, password);
        currentUser.value = user;
        await syncFavoritesForUser(user.id);

        if (mounted) {
          Navigator.of(context).pop();
          showToast(
            context,
            'Bonjour, ${user.name} !',
            icon: CupertinoIcons.person_crop_circle_fill_badge_checkmark,
          );
        }
      } else {
        // Inscription (Register)
        final user = await ApiService.register(name, email, password);
        currentUser.value = user;
        await syncFavoritesForUser(user.id);

        if (mounted) {
          Navigator.of(context).pop();
          showToast(
            context,
            'Compte créé avec succès !',
            icon: CupertinoIcons.checkmark_seal_fill,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        showToast(
          context,
          e.toString().replaceAll('Exception: ', ''),
          icon: CupertinoIcons.exclamationmark_circle_fill,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = Theme.of(context).scaffoldBackgroundColor;
    final isRegister = _selectedSegment == 1;

    return Scaffold(
      appBar: CupertinoNavigationBar(
        middle: Text(isRegister ? 'Créer un compte' : 'Se connecter'),
        backgroundColor: background.withValues(alpha: 0.8),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 12),
            CupertinoSlidingSegmentedControl<int>(
              groupValue: _selectedSegment,
              children: const {
                0: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Text('Connexion'),
                ),
                1: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Text('Inscription'),
                ),
              },
              onValueChanged: (val) {
                if (val != null) setState(() => _selectedSegment = val);
              },
            ),
            const SizedBox(height: 32),
            if (isRegister) ...[
              CupertinoTextField(
                controller: _nameCtrl,
                placeholder: 'Nom complet',
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(height: 16),
            ],
            CupertinoTextField(
              controller: _emailCtrl,
              placeholder: 'Adresse email',
              keyboardType: TextInputType.emailAddress,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(height: 16),
            CupertinoTextField(
              controller: _passwordCtrl,
              placeholder: 'Mot de passe',
              obscureText: true,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              label: _isLoading
                  ? 'Traitement...'
                  : (isRegister ? "S'inscrire" : 'Se connecter'),
              icon: isRegister
                  ? CupertinoIcons.person_add
                  : CupertinoIcons.arrow_right_circle_fill,
              busy: _isLoading,
              onTap: _isLoading ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}