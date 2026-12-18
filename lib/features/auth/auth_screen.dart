import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/habit_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/tracker_provider.dart';
import '../../providers/garden_provider.dart';
import '../../providers/gamification_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isSignUp = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final authProv = context.read<AuthProvider>();
    final userProv = context.read<UserProvider>();

    bool ok;
    if (_isSignUp) {
      ok = await authProv.signUp(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        userProvider: userProv,
      );
    } else {
      ok = await authProv.signIn(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        userProvider: userProv,
        habitProvider: context.read<HabitProvider>(),
        challengeProvider: context.read<ChallengeProvider>(),
        trackerProvider: context.read<TrackerProvider>(),
        gardenProvider: context.read<GardenProvider>(),
        gamificationProvider: context.read<GamificationProvider>(),
      );
    }

    if (ok && mounted) {
      context.go('/home');
    } else if (!ok && mounted && authProv.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authProv.error!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProv = context.watch<AuthProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(_isSignUp ? 'Create Account' : 'Sign In')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Image.asset(
                AppConstants.logoPath,
                width: 84,
                height: 84,
                errorBuilder: (_, __, ___) =>
                    const Text('🌿', style: TextStyle(fontSize: 48)),
              ),
              const SizedBox(height: 10),
              Text(
                AppConstants.appName,
                style: GoogleFonts.raleway(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 4),
              ),
              Text(
                AppConstants.appTagline,
                style: GoogleFonts.lato(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),

              if (!authProv.isFirebaseConfigured)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: colorScheme.primary.withOpacity(0.25)),
                  ),
                  child: const Text(
                    'Local Development Mode: Add google-services.json and run flutterfire configure to enable Firebase Cloud Sync & Google Sign-In.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),

              if (_isSignUp) ...[
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                  validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? 'Enter your name' : null,
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => (v?.contains('@') != true)
                    ? 'Enter a valid email'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (v) => ((v?.length ?? 0) < 6)
                    ? 'Minimum 6 characters'
                    : null,
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: authProv.isLoading ? null : _submit,
                  child: authProv.isLoading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isSignUp ? 'Sign Up' : 'Log In'),
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: authProv.isLoading
                      ? null
                      : () async {
                          final ok = await authProv.signInWithGoogle(
                            userProvider: context.read<UserProvider>(),
                            habitProvider: context.read<HabitProvider>(),
                            challengeProvider:
                                context.read<ChallengeProvider>(),
                            trackerProvider: context.read<TrackerProvider>(),
                            gardenProvider: context.read<GardenProvider>(),
                            gamificationProvider:
                                context.read<GamificationProvider>(),
                          );
                          if (ok && mounted) {
                            context.go('/home');
                          } else if (!ok &&
                              mounted &&
                              authProv.error != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(authProv.error!)),
                            );
                          }
                        },
                  icon: const Icon(Icons.g_mobiledata_rounded, size: 24),
                  label: const Text('Continue with Google'),
                ),
              ),
              const SizedBox(height: 12),

              TextButton(
                onPressed: () => setState(() => _isSignUp = !_isSignUp),
                child: Text(_isSignUp
                    ? 'Already have an account? Log In'
                    : 'New to ELORA? Create Account'),
              ),
              TextButton(
                onPressed: () => context.go('/home'),
                child: const Text('Continue Offline as Local Explorer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
