
class WaterRecord {
  final int? id;
  final int amount;
  final DateTime dateTime;

  const WaterRecord({
    this.id,
    required this.amount,
    required this.dateTime,
  });

  // Convert object into database format
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'dateTime': dateTime.toIso8601String(),
    };
  }

  // Convert database data into object
  factory WaterRecord.fromMap(Map<String, dynamic> map) {
    return WaterRecord(
      id: map['id'] as int?,
      amount: map['amount'] as int,
      dateTime: DateTime.parse(map['dateTime'] as String),
    );
  }

  // Create an updated copy of the record
  WaterRecord copyWith({
    int? id,
    int? amount,
    DateTime? dateTime,
  }) {
    return WaterRecord(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      dateTime: dateTime ?? this.dateTime,
    );
  }
}
