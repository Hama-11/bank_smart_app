import 'package:flutter/material.dart';
import 'register.dart';
import 'home.dart';
import 'admin_login.dart';
import '../services/database_service.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final ibanCtrl = TextEditingController();
  final nameCtrl = TextEditingController();
  final _db = DatabaseService();
  bool _loading = false;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final name = nameCtrl.text.trim();
    final iban = ibanCtrl.text.trim();

    setState(() => _loading = true);
    final account = await _db.getAccountByCredentials(name, iban);
    if (!mounted) return;
    setState(() => _loading = false);

    if (account != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen(account: account)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Compte introuvable !")),
      );
    }
  }

  @override
  void dispose() {
    ibanCtrl.dispose();
    nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF2C5364)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 480),
                child: Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  elevation: 10,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 28, vertical: 36),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Bank Smart",
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            "Connectez-vous pour gérer vos comptes et vos cartes.",
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                          ),
                          SizedBox(height: 32),
                          TextFormField(
                            controller: nameCtrl,
                            decoration: InputDecoration(
                              labelText: "Nom du compte",
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "Le nom est obligatoire";
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 16),
                          TextFormField(
                            controller: ibanCtrl,
                            decoration: InputDecoration(
                              labelText: "IBAN",
                              prefixIcon: Icon(Icons.credit_card),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "L'IBAN est obligatoire";
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 24),
                          FilledButton(
                            onPressed: _loading ? null : _login,
                            style: FilledButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            child: _loading
                                ? SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : Text("Se connecter"),
                          ),
                          SizedBox(height: 12),
                          TextButton(
                            child: Text("Pas de compte ? Inscrivez-vous"),
                            onPressed: _loading
                                ? null
                                : () {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => RegisterScreen()));
                                  },
                          ),
                          OutlinedButton.icon(
                            icon: Icon(Icons.admin_panel_settings),
                            label: Text("Espace administrateur"),
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => AdminLoginScreen()));
                            },
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
