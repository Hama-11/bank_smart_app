import 'package:flutter/material.dart';
import '../models/account.dart';
import 'home.dart';
import '../services/database_service.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final ibanCtrl = TextEditingController();
  final depositCtrl = TextEditingController(text: '0');
  bool _loading = false;
  final _db = DatabaseService();

  @override
  void dispose() {
    nameCtrl.dispose();
    ibanCtrl.dispose();
    depositCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final name = nameCtrl.text.trim();
    final iban = ibanCtrl.text.trim();
    final depositText = depositCtrl.text.trim().replaceAll(',', '.');
    final balance = double.tryParse(depositText) ?? 0.0;

    setState(() => _loading = true);

    final exists = await _db.ibanExists(iban);

    if (exists) {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Compte déjà existant !")),
      );
      return;
    }

    final newAccount = await _db.insertAccount(Account(name: name, iban: iban, balance: balance));
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen(account: newAccount)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 500),
                child: Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  elevation: 12,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            "Créer un compte",
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            "Rejoignez Bank Smart et accédez à vos finances en toute sécurité.",
                            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                          ),
                          SizedBox(height: 24),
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
                              if (value.trim().length < 3) {
                                return "Entrez au moins 3 caractères";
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
                            textCapitalization: TextCapitalization.characters,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "L'IBAN est obligatoire";
                              }
                              if (value.trim().length < 6) {
                                return "IBAN trop court";
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 16),
                          TextFormField(
                            controller: depositCtrl,
                            decoration: InputDecoration(
                              labelText: "Dépôt initial",
                              prefixIcon: Icon(Icons.savings_outlined),
                              suffixText: "DT",
                            ),
                            keyboardType: TextInputType.numberWithOptions(decimal: true),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return null;
                              }
                              final normalized = value.replaceAll(',', '.');
                              final amount = double.tryParse(normalized);
                              if (amount == null || amount < 0) {
                                return "Montant invalide";
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 24),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: const [
                              _FeatureChip(icon: Icons.lock, label: "Données sécurisées"),
                              _FeatureChip(icon: Icons.phone_iphone, label: "100% mobile"),
                              _FeatureChip(icon: Icons.support_agent, label: "Support 24/7"),
                            ],
                          ),
                          SizedBox(height: 24),
                          FilledButton(
                            onPressed: _loading ? null : _register,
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
                                : Text("Créer mon espace"),
                          ),
                          SizedBox(height: 12),
                          TextButton(
                            onPressed: _loading ? null : () => Navigator.pop(context),
                            child: Text("J'ai déjà un compte"),
                          ),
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

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
      label: Text(label),
      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(.08),
      shape: StadiumBorder(),
    );
  }
}
