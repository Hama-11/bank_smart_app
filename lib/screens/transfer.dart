import 'package:flutter/material.dart';
import '../models/account.dart';
import '../services/database_service.dart';

class TransferScreen extends StatefulWidget {
  final Account account;
  final ValueChanged<Account> onTransferCompleted;

  const TransferScreen({
    super.key,
    required this.account,
    required this.onTransferCompleted,
  });

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _form = GlobalKey<FormState>();
  final _db = DatabaseService();
  final _toIban = TextEditingController();
  final _amount = TextEditingController();
  bool _processing = false;
  late Account _fromAccount;

  @override
  void initState() {
    super.initState();
    _fromAccount = widget.account;
  }

  @override
  void didUpdateWidget(covariant TransferScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.account.id != widget.account.id || oldWidget.account.balance != widget.account.balance) {
      _fromAccount = widget.account;
    }
  }

  Future<void> _submit() async {
    if (_fromAccount.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Compte invalide, veuillez vous reconnecter.")),
      );
      return;
    }
    if (!_form.currentState!.validate()) {
      return;
    }
    final amt = double.tryParse(_amount.text.trim().replaceAll(',', '.'));
    if (amt == null || amt <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Montant invalide.")),
      );
      return;
    }

    setState(() => _processing = true);
    try {
      final updatedAccount = await _db.transferFunds(
        fromAccountId: _fromAccount.id!,
        destinationIban: _toIban.text.trim(),
        amount: amt,
      );
      _amount.clear();
      _toIban.clear();
      if (!mounted) return;
      setState(() {
        _fromAccount = updatedAccount;
        _processing = false;
      });
      widget.onTransferCompleted(updatedAccount);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Virement effectué")));
    } on TransferException catch (error) {
      if (!mounted) return;
      setState(() => _processing = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _processing = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur inattendue. Veuillez réessayer.")));
    }
  }

  @override
  void dispose() {
    _toIban.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Nouveau Virement", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Card(
              color: Color(0xFFE8F5E9),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                title: Text(_fromAccount.name, style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(_fromAccount.iban),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "${_fromAccount.balance.toStringAsFixed(2)} DT",
                      style: TextStyle(color: Color(0xFF388E3C), fontWeight: FontWeight.bold),
                    ),
                    Text("Solde disponible", style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _toIban,
              decoration: InputDecoration(labelText: "IBAN destinataire"),
              textCapitalization: TextCapitalization.characters,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "L'IBAN destinataire est requis";
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _amount,
              decoration: InputDecoration(labelText: "Montant (DT)"),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Le montant est requis";
                }
                final normalized = value.replaceAll(',', '.');
                final amount = double.tryParse(normalized);
                if (amount == null || amount <= 0) {
                  return "Entrez un montant valide";
                }
                if (amount > _fromAccount.balance) {
                  return "Solde insuffisant";
                }
                return null;
              },
            ),
            SizedBox(height: 24),
            ElevatedButton(
              child: _processing
                  ? SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : Text("Envoyer"),
              onPressed: _processing ? null : _submit,
            )
          ],
        ),
      ),
    );
  }
}

class TransferPage extends StatelessWidget {
  final Account account;

  const TransferPage({super.key, required this.account});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nouveau virement"),
      ),
      body: TransferScreen(
        account: account,
        onTransferCompleted: (updatedAccount) {
          Navigator.of(context).pop(updatedAccount);
        },
      ),
    );
  }
}