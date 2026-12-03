import 'package:flutter/material.dart';
import '../models/restaurant/restaurant_model.dart';
import '../repositories/restaurant_repository.dart';
import '../services/api_exception.dart';

enum RestaurantStatus { initial, loading, success, error }

class RestaurantViewModel extends ChangeNotifier {
  final RestaurantRepository _repository;

  RestaurantViewModel({RestaurantRepository? repository})
      : _repository = repository ?? RestaurantRepositoryImpl();

  RestaurantStatus _status = RestaurantStatus.initial;
  RestaurantStatus get status => _status;

  bool get isLoading => _status == RestaurantStatus.loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<RestaurantModel> _restaurants = [];
  List<RestaurantModel> get restaurants => _restaurants;

  Future<void> fetchRestaurants() async {
    _status = RestaurantStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _restaurants = await _repository.getRestaurants();
      _status = RestaurantStatus.success;
      notifyListeners();
    } catch (e) {
      if (e is ApiException) {
        _errorMessage = e.message;
      } else {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      }
      _status = RestaurantStatus.error;
      notifyListeners();
    }
  }
}
