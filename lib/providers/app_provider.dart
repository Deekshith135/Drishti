import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/api_service.dart';

class AppProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  // User state
  User? _currentUser;
  Map<String, dynamic>? _userInfo;
  bool _isAuthenticated = false;
  
  // Dashboard state
  Map<String, dynamic>? _dashboardStats;
  bool _isDashboardLoading = false;
  
  // Farms state
  List<dynamic> _farms = [];
  bool _isFarmsLoading = false;
  
  // Analyses state
  List<dynamic> _analyses = [];
  bool _isAnalysesLoading = false;
  
  // Diseases state
  List<dynamic> _diseases = [];
  bool _isDiseasesLoading = false;
  
  // Fertilizers state
  List<dynamic> _fertilizers = [];
  List<dynamic> _suppliers = [];
  bool _isFertilizersLoading = false;
  
  // Connectivity state
  bool _isOnline = true;
  
  // Getters
  User? get currentUser => _currentUser;
  Map<String, dynamic>? get userInfo => _userInfo;
  bool get isAuthenticated => _isAuthenticated;
  
  Map<String, dynamic>? get dashboardStats => _dashboardStats;
  bool get isDashboardLoading => _isDashboardLoading;
  
  List<dynamic> get farms => _farms;
  bool get isFarmsLoading => _isFarmsLoading;
  
  List<dynamic> get analyses => _analyses;
  bool get isAnalysesLoading => _isAnalysesLoading;
  
  List<dynamic> get diseases => _diseases;
  bool get isDiseasesLoading => _isDiseasesLoading;
  
  List<dynamic> get fertilizers => _fertilizers;
  List<dynamic> get suppliers => _suppliers;
  bool get isFertilizersLoading => _isFertilizersLoading;
  
  bool get isOnline => _isOnline;
  
  // Initialize user
  Future<void> setUser(User? user) async {
    _currentUser = user;
    _isAuthenticated = user != null;
    
    if (user != null) {
      // For current backend implementation, use Firebase UID as bearer token
      _apiService.setAuthToken(user.uid);
      // Ensure user exists/updated on backend
      await _apiService.registerUser(
        firebaseUid: user.uid,
        email: user.email,
        phoneNumber: user.phoneNumber,
        displayName: user.displayName,
      );
      await loadUserInfo();
    }
    
    notifyListeners();
  }
  
  // Load user info from backend
  Future<void> loadUserInfo() async {
    try {
      _userInfo = await _apiService.getCurrentUser();
      _isOnline = true;
      notifyListeners();
    } catch (e) {
      print('Error loading user info: $e');
      _isOnline = false;
    }
  }
  
  // Dashboard operations
  Future<void> loadDashboardStats() async {
    _isDashboardLoading = true;
    notifyListeners();
    
    try {
      _dashboardStats = await _apiService.getDashboardStats();
      _isOnline = true;
    } catch (e) {
      print('Error loading dashboard stats: $e');
      _isOnline = false;
      _dashboardStats = {
        'total_farms': 0,
        'total_crops': 0,
        'healthy_crops': 0,
        'at_risk_crops': 0,
        'diseased_crops': 0,
        'recent_analyses': 0,
      };
    } finally {
      _isDashboardLoading = false;
      notifyListeners();
    }
  }
  
  // Farm operations
  Future<void> loadFarms() async {
    _isFarmsLoading = true;
    notifyListeners();
    
    try {
      _farms = await _apiService.getFarms();
      _isOnline = true;
    } catch (e) {
      print('Error loading farms: $e');
      _isOnline = false;
      _farms = [];
    } finally {
      _isFarmsLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> addFarm(Map<String, dynamic> farmData) async {
    try {
      await _apiService.createFarm(
        name: farmData['name'],
        location: farmData['location'],
        latitude: farmData['latitude'],
        longitude: farmData['longitude'],
        area: farmData['area'],
      );
      await loadFarms();
      await loadDashboardStats();
    } catch (e) {
      print('Error adding farm: $e');
      rethrow;
    }
  }
  
  Future<void> deleteFarm(int farmId) async {
    try {
      await _apiService.deleteFarm(farmId);
      await loadFarms();
      await loadDashboardStats();
    } catch (e) {
      print('Error deleting farm: $e');
      rethrow;
    }
  }
  
  // Analysis operations
  Future<void> loadAnalyses() async {
    _isAnalysesLoading = true;
    notifyListeners();
    
    try {
      _analyses = await _apiService.getAnalyses(limit: 50);
      _isOnline = true;
    } catch (e) {
      print('Error loading analyses: $e');
      _isOnline = false;
      _analyses = [];
    } finally {
      _isAnalysesLoading = false;
      notifyListeners();
    }
  }
  
  // Disease operations
  Future<void> loadDiseases() async {
    _isDiseasesLoading = true;
    notifyListeners();
    
    try {
      _diseases = await _apiService.getDiseases();
      _isOnline = true;
    } catch (e) {
      print('Error loading diseases: $e');
      _isOnline = false;
      _diseases = [];
    } finally {
      _isDiseasesLoading = false;
      notifyListeners();
    }
  }
  
  // Fertilizer operations
  Future<void> loadFertilizers() async {
    _isFertilizersLoading = true;
    notifyListeners();
    
    try {
      _fertilizers = await _apiService.getFertilizers();
      _suppliers = await _apiService.getSuppliers();
      _isOnline = true;
    } catch (e) {
      print('Error loading fertilizers: $e');
      _isOnline = false;
      _fertilizers = [];
      _suppliers = [];
    } finally {
      _isFertilizersLoading = false;
      notifyListeners();
    }
  }
  
  // Analyze image via backend
  Future<Map<String, dynamic>> analyzeImage(File imageFile, {int? cropSectionId}) async {
    try {
      final result = await _apiService.analyzeImage(
        imageFile: imageFile,
        cropSectionId: cropSectionId,
      );
      // Optionally refresh analyses history
      await loadAnalyses();
      return result;
    } catch (e) {
      rethrow;
    }
  }
  
  // Refresh all data
  Future<void> refreshAll() async {
    await Future.wait([
      loadDashboardStats(),
      loadFarms(),
      loadAnalyses(),
      loadDiseases(),
      loadFertilizers(),
    ]);
  }
  
  // Logout
  void logout() {
    _currentUser = null;
    _userInfo = null;
    _isAuthenticated = false;
    _dashboardStats = null;
    _farms = [];
    _analyses = [];
    _diseases = [];
    _fertilizers = [];
    _suppliers = [];
    notifyListeners();
  }
}
