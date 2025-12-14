import 'package:flutter/material.dart';
import '../models/account.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';
import '../navigation/app_navigator.dart';
import 'transfer.dart';
import 'cards.dart';
import 'notifications.dart';
import 'admin_login.dart';

class HomeScreen extends StatefulWidget {
  final Account account;

  const HomeScreen({super.key, required this.account});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  late Account _account;
  final _db = DatabaseService();

  @override
  void initState() {
    super.initState();
    _account = widget.account;
    if (_account.id != null) {
      _refreshAccount();
    }
  }

  Future<void> _refreshAccount() async {
    if (_account.id == null) return;
    final updated = await _db.getAccountById(_account.id!);
    if (!mounted || updated == null) return;
    setState(() => _account = updated);
  }

  Future<void> _openTransfer() async {
    final updatedAccount = await Navigator.push<Account>(
      context,
      MaterialPageRoute(
        builder: (_) => TransferPage(
          account: _account,
        ),
      ),
    );
    if (updatedAccount != null) {
      setState(() => _account = updatedAccount);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Bank App",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.admin_panel_settings_outlined),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => AdminLoginScreen()));
            },
          ),
          IconButton(
            icon: Icon(Icons.logout),
            tooltip: "Déconnexion",
            onPressed: () => navigateToLogin(context),
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey[600],
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Accueil"),
          BottomNavigationBarItem(icon: Icon(Icons.send), label: "Virement"),
          BottomNavigationBarItem(icon: Icon(Icons.credit_card), label: "Cartes"),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: "Alertes"),
        ],
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }

  Widget _buildBody() {
    switch (_index) {
      case 0:
        return AccountOverview(
          account: _account,
          onRefreshAccount: _refreshAccount,
          onInitiateTransfer: _openTransfer,
        );
      case 1:
        return TransferScreen(
          account: _account,
          onTransferCompleted: (updatedAccount) {
            setState(() => _account = updatedAccount);
          },
        );
      case 2:
        return CardsScreen();
      case 3:
        return NotificationsScreen();
      default:
        return SizedBox.shrink();
    }
  }
}

class AccountOverview extends StatefulWidget {
  final Account account;
  final Future<void> Function() onRefreshAccount;
  final VoidCallback onInitiateTransfer;

  const AccountOverview({
    super.key,
    required this.account,
    required this.onRefreshAccount,
    required this.onInitiateTransfer,
  });

  @override
  State<AccountOverview> createState() => _AccountOverviewState();
}

class _AccountOverviewState extends State<AccountOverview> {
  final _db = DatabaseService();
  List<TransactionModel> _transactions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() => _loading = true);
    final transactions = await _db.fetchTransactions(limit: 20);
    if (!mounted) return;
    setState(() {
      _transactions = transactions;
      _loading = false;
    });
  }

  Future<void> _handleRefresh() async {
    await Future.wait([
      widget.onRefreshAccount(),
      _loadTransactions(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: ListView(
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16),
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Color(0xFFC8E6C9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "Solde Total: ${widget.account.balance.toStringAsFixed(2)} DT",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B5E20),
              ),
            ),
          ),
          SizedBox(height: 20),
          Text("Mon compte", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            color: Color(0xFFE8F5E9),
            child: ListTile(
              title: Text(widget.account.name, style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(widget.account.iban),
              trailing: Text(
                "${widget.account.balance.toStringAsFixed(2)} DT",
                style: TextStyle(color: Color(0xFF388E3C)),
              ),
            ),
          ),
          SizedBox(height: 20),
          SizedBox(height: 20),
          Text("Dernières Transactions:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ..._transactions.map((t) => Card(
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                color: Color(0xFFF1F8E9),
                child: ListTile(
                  title: Text(t.description),
                  subtitle: Text(t.date.toString()),
                  trailing: Text("${t.amount} DT", style: TextStyle(color: Colors.redAccent)),
                ),
              )),
        ],
      ),
    );
  }
}
