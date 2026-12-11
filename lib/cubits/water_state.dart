
import 'package:equatable/equatable.dart';
import '../models/water_record.dart';

class WaterState extends Equatable {
  final List<WaterRecord> records;
  final bool isLoading;
  final String? error;

  const WaterState({
    this.records = const [],
    this.isLoading = false,
    this.error,
  });

  // Get today's water records
  List<WaterRecord> get todayRecords {
    final now = DateTime.now();

    return records.where((record) {
      return record.dateTime.year == now.year &&
          record.dateTime.month == now.month &&
          record.dateTime.day == now.day;
    }).toList();
  }

  // Calculate today's total water intake
  int get todayTotal {
    return todayRecords.fold(
      0,
          (total, record) => total + record.amount,
    );
  }

  // Create updated state
  WaterState copyWith({
    List<WaterRecord>? records,
    bool? isLoading,
    String? error,
  }) {
    return WaterState(
      records: records ?? this.records,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
    records,
    isLoading,
    error,
  ];
}
