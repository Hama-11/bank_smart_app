class Bankcard {
  final int? id;
  final String number;
  final bool isActive;

  const Bankcard({
    this.id,
    required this.number,
    required this.isActive,
  });

  Bankcard copyWith({
    int? id,
    String? number,
    bool? isActive,
  }) {
    return Bankcard(
      id: id ?? this.id,
      number: number ?? this.number,
      isActive: isActive ?? this.isActive,
    );
  }

  factory Bankcard.fromMap(Map<String, dynamic> map) {
    return Bankcard(
      id: map['id'] as int?,
      number: map['number'] as String,
      isActive: (map['is_active'] as int) == 1,
    );
  }

  Map<String, dynamic> toMap({bool includeId = true}) {
    final map = <String, dynamic>{
      'number': number,
      'is_active': isActive ? 1 : 0,
    };
    if (includeId && id != null) {
      map['id'] = id;
    }
    return map;
  }
}