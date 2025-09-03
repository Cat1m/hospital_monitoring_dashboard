import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/dashboard_models.dart';

class DashboardProvider extends ChangeNotifier {
  final ApiService _apiService;

  DashboardProvider(this._apiService);

  // Loading states
  bool _isLoadingDashboard = false;
  bool _isLoadingLogin = false;
  bool _isLoadingTopApis = false;
  bool _isLoadingRegistrations = false;
  bool _isLoadingBusiness = false;

  // Data
  DashboardData? _dashboardData;
  LoginAnalytics? _loginAnalytics;
  List<TopApiUsage> _topApiUsage = [];
  RegistrationAnalytics? _registrationAnalytics;
  BusinessMetrics? _businessMetrics;

  // Error states
  String? _error;

  // Selected time range
  int _selectedHours = 24;

  // Getters
  bool get isLoadingDashboard => _isLoadingDashboard;
  bool get isLoadingLogin => _isLoadingLogin;
  bool get isLoadingTopApis => _isLoadingTopApis;
  bool get isLoadingRegistrations => _isLoadingRegistrations;
  bool get isLoadingBusiness => _isLoadingBusiness;

  DashboardData? get dashboardData => _dashboardData;
  LoginAnalytics? get loginAnalytics => _loginAnalytics;
  List<TopApiUsage> get topApiUsage => _topApiUsage;
  RegistrationAnalytics? get registrationAnalytics => _registrationAnalytics;
  BusinessMetrics? get businessMetrics => _businessMetrics;

  String? get error => _error;
  int get selectedHours => _selectedHours;

  // Set time range
  void setTimeRange(int hours) {
    _selectedHours = hours;
    notifyListeners();
    loadAllData();
  }

  // Load all data
  Future<void> loadAllData() async {
    await Future.wait([
      loadDashboardData(),
      loadLoginAnalytics(),
      loadTopApiUsage(),
      loadRegistrationAnalytics(),
      loadBusinessMetrics(),
    ]);
  }

  // Load dashboard data
  Future<void> loadDashboardData() async {
    _isLoadingDashboard = true;
    _error = null;
    notifyListeners();

    try {
      _dashboardData = await _apiService.getDashboardData();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingDashboard = false;
      notifyListeners();
    }
  }

  // Load login analytics
  Future<void> loadLoginAnalytics() async {
    _isLoadingLogin = true;
    notifyListeners();

    try {
      _loginAnalytics = await _apiService.getLoginAnalytics(_selectedHours);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingLogin = false;
      notifyListeners();
    }
  }

  // Load top API usage
  Future<void> loadTopApiUsage() async {
    _isLoadingTopApis = true;
    notifyListeners();

    try {
      _topApiUsage = await _apiService.getTopApiUsage(20, _selectedHours);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingTopApis = false;
      notifyListeners();
    }
  }

  // Load registration analytics
  Future<void> loadRegistrationAnalytics() async {
    _isLoadingRegistrations = true;
    notifyListeners();

    try {
      _registrationAnalytics = await _apiService.getRegistrationAnalytics(
        _selectedHours,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingRegistrations = false;
      notifyListeners();
    }
  }

  // Load business metrics
  Future<void> loadBusinessMetrics() async {
    _isLoadingBusiness = true;
    notifyListeners();

    try {
      _businessMetrics = await _apiService.getBusinessMetrics(_selectedHours);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingBusiness = false;
      notifyListeners();
    }
  }

  // Refresh all data
  Future<void> refresh() async {
    await loadAllData();
  }
}
