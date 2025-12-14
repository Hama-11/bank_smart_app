import 'package:flutter/material.dart';

import '../models/account.dart';
import '../models/card_model.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';

class AdminScreen extends StatefulWidget {
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _db = DatabaseService();
  bool _loading = true;
  List<Account> _accounts = [];
  List<TransactionModel> _transactions = [];
  List<Bankcard> _cards = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final accounts = await _db.fetchAccounts();
    final transactions = await _db.fetchTransactions(limit: 20);
    final cards = await _db.fetchCards();
    if (!mounted) return;
    setState(() {
      _accounts = accounts;
      _transactions = transactions;
      _cards = cards;
      _loading = false;
    });
  }

  double get _totalBalance => _accounts.fold(0.0, (sum, acc) => sum + acc.balance);
  int get _activeCards => _cards.where((c) => c.isActive).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Console administrateur"),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loading ? null : () {
              setState(() => _loading = true);
              _loadData();
            },
          )
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                physics: AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(16),
                children: [
                  Text(
                    "Vue d'ensemble",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _StatCard(
                        label: "Solde total",
                        value: "${_totalBalance.toStringAsFixed(2)} DT",
                        icon: Icons.account_balance_wallet_outlined,
                        color: Color(0xFF43A047),
                      ),
                      _StatCard(
                        label: "Comptes",
                        value: _accounts.length.toString(),
                        icon: Icons.people_outline,
                        color: Color(0xFF1E88E5),
                      ),
                      _StatCard(
                        label: "Transactions",
                        value: _transactions.length.toString(),
                        icon: Icons.swap_horiz,
                        color: Color(0xFFF4511E),
                      ),
                      _StatCard(
                        label: "Cartes actives",
                        value: "$_activeCards / ${_cards.length}",
                        icon: Icons.credit_card,
                        color: Color(0xFF8E24AA),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  _SectionTitle(title: "Comptes clients", icon: Icons.account_circle_outlined),
                  ..._accounts.map(
                    (acc) => Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(.1),
                          child: Text(acc.name.substring(0, 1).toUpperCase()),
                        ),
                        title: Text(acc.name, style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(acc.iban),
                        trailing: Text("${acc.balance.toStringAsFixed(2)} DT"),
                      ),
                    ),
                  ),
                  SizedBox(height: 24),
                  _SectionTitle(title: "Dernières transactions", icon: Icons.timeline),
                  ..._transactions.map(
                    (tx) => Card(
                      child: ListTile(
                        leading: Icon(
                          tx.amount >= 0 ? Icons.arrow_downward : Icons.arrow_upward,
                          color: tx.amount >= 0 ? Colors.green : Colors.redAccent,
                        ),
                        title: Text(tx.description),
                        subtitle: Text(tx.date.toString()),
                        trailing: Text(
                          "${tx.amount.toStringAsFixed(2)} DT",
                          style: TextStyle(
                            color: tx.amount >= 0 ? Colors.green : Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(.15),
                child: Icon(icon, color: color),
              ),
              SizedBox(height: 12),
              Text(label, style: TextStyle(color: Colors.grey[600])),
              SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

