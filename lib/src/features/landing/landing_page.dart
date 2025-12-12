// lib/src/features/landing/landing_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/ui/rounded_button.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.light();
    return Theme(
      data: theme,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Row(children: [
                      CircleAvatar(backgroundColor: AppColors.primary, child: const Text('EQ', style: TextStyle(color: Colors.white))),
                      const SizedBox(width: 12),
                      const Text('EduQuiz', style: TextStyle(fontWeight: FontWeight.bold)),
                      const Spacer(),
                      IconButton(onPressed: () { /* theme toggle later */ }, icon: const Icon(Icons.wb_sunny_outlined)),
                    ]),
                    const SizedBox(height: 12),
                    const Chip(label: Text('Apprendre • Jouer • Gagner'), backgroundColor: Color(0xFFEDE7FF)),
                    const SizedBox(height: 12),
                    const Text('Améliorez vos connaissances\navec des quiz rapides', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Gagnez des points, débloquez des badges et grimpez dans le classement.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 12),
                    ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset('assets/images/placeholder_landing.png', width: 220, height: 200, fit: BoxFit.cover)),
                    const SizedBox(height: 18),

                    // Replaced RoundedButton with ElevatedButton.icon to ensure the button text is white
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => GoRouter.of(context).go('/register'),
                        icon: const Icon(Icons.rocket_launch),
                        label: const Text('Commencer', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),
                    RoundedButton(label: 'Connexion', onPressed: () => GoRouter.of(context).go('/login'), style: RoundedButtonStyle.outline),
                    const SizedBox(height: 8),
                    const Text('En continuant, vous acceptez nos conditions', style: TextStyle(fontSize: 12, color: AppColors.muted))
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}