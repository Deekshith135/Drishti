import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../services/mock_api_service.dart';
import 'login_screen.dart';
import 'farm_list_screen.dart';
import 'analysis_screen.dart';
import 'analysis_history_screen.dart';
import 'fertilizer_screen.dart';
import 'disease_info_screen.dart';
import 'analytics_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static final AuthService _authService = AuthService();
  final ApiService _apiService = ApiService();
  final MockApiService _mockApiService = MockApiService();
  bool _usingMockData = false;
  
  Map<String, dynamic>? _stats;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDashboardStats();
  }

  Future<void> _loadDashboardStats() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Get Firebase token and set it
      final currentUser = _authService.currentUser;
      if (currentUser != null) {
        final token = await currentUser.getIdToken();
        _apiService.setAuthToken(token!);
      }

      // Try real API first
      final stats = await _apiService.getDashboardStats();
      
      setState(() {
        _stats = stats;
        _isLoading = false;
        _usingMockData = false;
      });
    } catch (e) {
      print('Backend unavailable, using mock data: $e');
      // Fallback to mock data
      try {
        final mockStats = await _mockApiService.getDashboardStats();
        setState(() {
          _stats = mockStats;
          _isLoading = false;
          _usingMockData = true;
          _errorMessage = 'Using demo data (Backend offline)';
        });
      } catch (mockError) {
        print('Error loading mock data: $mockError');
        setState(() {
          _errorMessage = 'Failed to load data';
          _isLoading = false;
          _stats = {
            'total_farms': 0,
            'total_crops': 0,
            'healthy_crops': 0,
            'at_risk_crops': 0,
            'diseased_crops': 0,
            'recent_analyses': 0,
          };
        });
      }
    }
  }

  Future<void> _handleLogout(BuildContext context) async {
    print("Logout Tapped");
    await _authService.signOut();
    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  void _navigateToFarms(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FarmListScreen()),
    );
  }

  void _navigateToFertilizers(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FertilizerScreen()),
    );
  }

  void _navigateToDiseaseInfo(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const DiseaseInfoScreen()),
    );
  }

  void _navigateToAnalytics(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AnalyticsScreen()),
    );
  }

  void _navigateToAnalysisHistory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AnalysisHistoryScreen()),
    );
  }

  void _navigateToProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, ${_authService.userDisplayName}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardStats,
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => _navigateToProfile(context),
            tooltip: 'Profile',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboardStats,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_errorMessage != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.warning, color: Colors.orange),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _usingMockData 
                                    ? 'Using demo data (Backend offline)'
                                    : 'Using cached data. Pull to refresh.',
                                  style: TextStyle(color: Colors.orange.shade200),
                                ),
                              ),
                            ],
                          ),
                        ),
                      // Summary Cards
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.2,
                        children: [
                          // Total Crops Card
                          GestureDetector(
                            onTap: () => _navigateToFarms(context),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.agriculture,
                                      size: 36,
                                      color: Colors.green,
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Total Crops',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${_stats?['total_crops'] ?? 0}',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          
                          // Healthy Crops Card
                          Card(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                gradient: LinearGradient(
                                  colors: [Colors.green.shade700, Colors.green.shade500],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.check_circle,
                                      size: 36,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Healthy',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${_stats?['healthy_crops'] ?? 0}',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          
                          // At Risk Crops Card
                          Card(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                gradient: LinearGradient(
                                  colors: [Colors.orange.shade700, Colors.orange.shade500],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.warning,
                                      size: 36,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'At Risk',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${_stats?['at_risk_crops'] ?? 0}',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          
                          // Diseased Crops Card
                          Card(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                gradient: LinearGradient(
                                  colors: [Colors.red.shade700, Colors.red.shade500],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.error,
                                      size: 36,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Diseased',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${_stats?['diseased_crops'] ?? 0}',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      // Quick Actions
                      const SizedBox(height: 20),
                      const Text(
                        'Quick Actions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _navigateToFertilizers(context),
                              icon: const Icon(Icons.eco),
                              label: const Text('Fertilizers'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _navigateToDiseaseInfo(context),
                              icon: const Icon(Icons.medical_services),
                              label: const Text('Disease Info'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _navigateToAnalysisHistory(context),
                              icon: const Icon(Icons.history),
                              label: const Text('History'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _navigateToAnalytics(context),
                              icon: const Icon(Icons.analytics),
                              label: const Text('Analytics'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AnalysisScreen()),
          );
        },
        icon: const Icon(Icons.camera_alt),
        label: const Text('Analyze'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
