class Account {
  final int? id;
  final String name;
  final String iban;
  final double balance;

  const Account({
    this.id,
    required this.name,
    required this.iban,
    required this.balance,
  });

  Account copyWith({
    int? id,
    String? name,
    String? iban,
    double? balance,
  }) {
    return Account(
      id: id ?? this.id,
      name: name ?? this.name,
      iban: iban ?? this.iban,
      balance: balance ?? this.balance,
    );
  }

  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      id: map['id'] as int?,
      name: map['name'] as String,
      iban: map['iban'] as String,
      balance: (map['balance'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap({bool includeId = true}) {
    final map = <String, dynamic>{
      'name': name,
      'iban': iban,
      'balance': balance,
    };
    if (includeId && id != null) {
      map['id'] = id;
    }
    return map;
  }
}