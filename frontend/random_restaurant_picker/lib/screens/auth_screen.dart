import 'package:flutter/material.dart';
import '../l10n/l10n_extensions.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  static const routeName = '/auth';
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 220,
                child: const Icon(
                  Icons.account_circle,
                  size: 180,
                  color: Colors.deepOrange,
                ),
              ),
              const SizedBox(height: 16),
              Text(context.t('welcome_back'), style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              TextField(controller: _emailController, decoration: InputDecoration(hintText: context.t('email'), prefixIcon: const Icon(Icons.mail_outline))),
              const SizedBox(height: 12),
              TextField(controller: _passController, decoration: InputDecoration(hintText: context.t('password'), prefixIcon: const Icon(Icons.lock_outline)), obscureText: true),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: () => Navigator.of(context).pushReplacementNamed(HomeScreen.routeName), child: Text(context.t('login'))),
              const SizedBox(height: 12),
              Row(children: [const Expanded(child: Divider()), Padding(padding: const EdgeInsets.symmetric(horizontal: 8.0), child: Text(context.t('or_continue_with'))), const Expanded(child: Divider())]),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [IconButton(onPressed: () {}, icon: const Icon(Icons.account_circle)), IconButton(onPressed: () {}, icon: const Icon(Icons.apple))]),
              const SizedBox(height: 12),
              TextButton(onPressed: () {}, child: Text(context.t('new_here'))),
            ],
          ),
        ),
      ),
    );
  }
}
