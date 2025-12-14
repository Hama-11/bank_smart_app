import 'package:flutter/material.dart';
import '../models/card_model.dart';
import '../services/database_service.dart';


class CardsScreen extends StatefulWidget {
  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  final _db = DatabaseService();
  List<Bankcard> _cards = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  Future<void> _loadCards() async {
    final cards = await _db.fetchCards();
    if (!mounted) return;
    setState(() {
      _cards = cards;
      _loading = false;
    });
  }

  Future<void> _toggleCard(int index, bool value) async {
    final card = _cards[index].copyWith(isActive: value);
    setState(() => _cards[index] = card);
    await _db.updateCard(card);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: _loadCards,
      child: ListView.builder(
        physics: AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16),
        itemCount: _cards.length,
        itemBuilder: (context, i) {
          final card = _cards[i];
          return Card(
            child: SwitchListTile(
              title: Text("•••• ${card.number.substring(card.number.length - 4)}"),
              subtitle: Text(card.isActive ? "Active" : "Gelée"),
              value: card.isActive,
              onChanged: (v) => _toggleCard(i, v),
            ),
          );
        },
      ),
    );
  }
}