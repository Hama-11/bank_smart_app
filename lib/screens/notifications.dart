import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';
class NotificationsScreen extends StatefulWidget {
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _db = DatabaseService();
  List<TransactionModel> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final transactions = await _db.fetchTransactions(limit: 50);
    if (!mounted) return;
    setState(() {
      _notifications = transactions;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: _loadNotifications,
      child: ListView.builder(
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16),
        itemCount: _notifications.length,
        itemBuilder: (context, i) {
          final t = _notifications[i];
          return Card(
            child: ListTile(
              leading: Icon(Icons.notifications),
              title: Text(t.description),
              subtitle: Text(t.date.toString()),
              trailing: Text("${t.amount} DT"),
            ),
          );
        },
      ),
    );
  }
}