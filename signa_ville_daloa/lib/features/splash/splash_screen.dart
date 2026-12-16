import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../data/database.dart';
import '../../data/services.dart';
import '../../widgets/common.dart';
import '../authentication/auth_screen.dart';
import '../home/home_screen.dart';

/// Écran de démarrage : ouvre la base de données puis choisit l'écran suivant.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      await AppDatabase.instance;
      await Session.load();
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => Session.citizen == null ? const AuthScreen() : const HomeScreen(),
      ));
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.green,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppLogo(size: 130),
              const SizedBox(height: 24),
              const Text(AppConstants.appName,
                  style: TextStyle(color: AppColors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(AppConstants.slogan,
                  textAlign: TextAlign.center, style: TextStyle(color: AppColors.white, fontSize: 16)),
              const SizedBox(height: 32),
              if (_error == null)
                const CircularProgressIndicator(color: AppColors.white)
              else ...[
                Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.white)),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    setState(() => _error = null);
                    _start();
                  },
                  style: TextButton.styleFrom(foregroundColor: AppColors.white),
                  child: const Text('Réessayer'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
