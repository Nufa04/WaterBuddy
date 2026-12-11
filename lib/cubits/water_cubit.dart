
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/water_record.dart';
import '../services/database_service.dart';
import 'water_state.dart';

class WaterCubit extends Cubit<WaterState> {
  final DatabaseService _databaseService =
      DatabaseService.instance;

  WaterCubit() : super(const WaterState());

  // Load all water records
  Future<void> loadRecords() async {
    emit(state.copyWith(isLoading: true));

    try {
      final records =
      await _databaseService.getAllRecords();

      if (isClosed) return;

      emit(state.copyWith(
        records: records,
        isLoading: false,
      ));
    } catch (e) {
      if (isClosed) return;

      emit(state.copyWith(
        isLoading: false,
        error: e.toString(),
      ));
    }
  }

  // Add a new water record
  Future<void> addWater(int amount) async {
    if (state.isLoading) return;

    if (amount <= 0) {
      emit(state.copyWith(
        error: 'Please enter a valid amount.',
      ));
      return;
    }

    emit(state.copyWith(isLoading: true));

    try {
      final record = WaterRecord(
        amount: amount,
        dateTime: DateTime.now(),
      );

      await _databaseService.insertRecord(record);

      if (isClosed) return;

      await loadRecords();
    } catch (e) {
      if (isClosed) return;

      emit(state.copyWith(
        isLoading: false,
        error: e.toString(),
      ));
    }
  }

  // Update an existing record
  Future<void> updateWater(
      WaterRecord record,
      ) async {
    if (state.isLoading) return;

    if (record.amount <= 0) {
      emit(state.copyWith(
        error: 'Please enter a valid amount.',
      ));
      return;
    }

    emit(state.copyWith(isLoading: true));

    try {
      await _databaseService.updateRecord(record);

      if (isClosed) return;

      await loadRecords();
    } catch (e) {
      if (isClosed) return;

      emit(state.copyWith(
        isLoading: false,
        error: e.toString(),
      ));
    }
  }

  // Delete a water record
  Future<void> deleteWater(int id) async {
    if (state.isLoading) return;

    emit(state.copyWith(isLoading: true));

    try {
      await _databaseService.deleteRecord(id);

      if (isClosed) return;

      await loadRecords();
    } catch (e) {
      if (isClosed) return;

      emit(state.copyWith(
        isLoading: false,
        error: e.toString(),
      ));
    }
  }
}
