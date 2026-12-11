
import 'package:flutter_test/flutter_test.dart';
import 'package:waterbuddy/models/water_record.dart';

void main() {
  test('Water record stores the correct amount', () {
    final record = WaterRecord(
      amount: 250,
      dateTime: DateTime(2026, 12, 5),
    );

    expect(record.amount, 250);
    expect(record.toMap()['amount'], 250);
  });

  test('Water record can be updated', () {
    final record = WaterRecord(
      amount: 250,
      dateTime: DateTime(2026, 12, 5),
    );

    final updated = record.copyWith(amount: 500);

    expect(updated.amount, 500);
    expect(record.amount, 250);
  });
}
