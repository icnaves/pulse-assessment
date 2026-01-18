import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/market_data_model.dart';

class MarketDataProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<MarketData> _marketData = [];
  bool _isLoading = false;
  String? _error;
  
  List<MarketData> get marketData => _marketData;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  Future<void> loadMarketData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final List<dynamic> data = await _apiService.getMarketData();

      _marketData = data
          .map((json) => MarketData.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e, stackTrace) {
      if (kDebugMode) {
        print('Error loading market data: $e');
        print(stackTrace);
      }
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
