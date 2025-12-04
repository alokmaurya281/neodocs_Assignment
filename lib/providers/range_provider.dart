import 'package:flutter/material.dart';
import '../models/range_model.dart';
import '../services/range_service.dart';

class RangeProvider extends ChangeNotifier {
  final RangeService _service = RangeService();
  TextEditingController inputController = TextEditingController();

  List<RangeModel> ranges = [];
  double inputValue = 0;
  bool isLoading = true;
  String? error;

  RangeProvider() {
    loadRanges();
  }

  Future<void> loadRanges() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      ranges = await _service.fetchRanges();
      // sort by start
      ranges.sort((a, b) => a.start.compareTo(b.start));
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void updateInput(String value) {
    inputValue = double.tryParse(value) ?? 0;
    notifyListeners();
  }
}
