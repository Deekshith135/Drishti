import 'package:flutter/material.dart';
import 'farm_map_screen.dart';
import 'analysis_detail_screen.dart';
import 'add_farm_screen.dart';
import '../services/api_service.dart';
import '../services/mock_api_service.dart';
import '../services/auth_service.dart';

class FarmListScreen extends StatefulWidget {
  const FarmListScreen({super.key});

  @override
  State<FarmListScreen> createState() => _FarmListScreenState();
}

class _FarmListScreenState extends State<FarmListScreen> {
  final ApiService _apiService = ApiService();
  final MockApiService _mockApiService = MockApiService();
  final AuthService _authService = AuthService();
  
  List<dynamic> _farms = [];
  Map<int, List<dynamic>> _farmCrops = {};
  bool _isLoading = true;
  bool _usingMockData = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFarms();
  }

  Future<void> _loadFarms() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Set auth token
      final currentUser = _authService.currentUser;
      if (currentUser != null) {
        final token = await currentUser.getIdToken();
        _apiService.setAuthToken(token!);
      }

      // Try real API first
      final farms = await _apiService.getFarms();
      
      // Load crops for each farm
      for (var farm in farms) {
        try {
          final crops = await _apiService.getCropSections(farm['id']);
          _farmCrops[farm['id']] = crops;
        } catch (e) {
          print('Error loading crops for farm ${farm['id']}: $e');
          _farmCrops[farm['id']] = [];
        }
      }
      
      setState(() {
        _farms = farms;
        _isLoading = false;
        _usingMockData = false;
      });
    } catch (e) {
      print('Backend unavailable, using mock data: $e');
      // Fallback to mock data
      try {
        final mockFarms = await _mockApiService.getFarms();
        setState(() {
          _farms = mockFarms;
          _isLoading = false;
          _usingMockData = true;
          _errorMessage = 'Using demo data (Backend offline)';
        });
      } catch (mockError) {
        setState(() {
          _errorMessage = 'Failed to load farms';
          _isLoading = false;
        });
      }
    }
  }

  void _navigateToMap(BuildContext context, dynamic farm) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FarmMapScreen(
        latitude: farm['latitude'] ?? 12.9716,
        longitude: farm['longitude'] ?? 77.5946,
        farmName: farm['name'],
      )),
    );
  }

  void _navigateToCropDetail(BuildContext context, dynamic crop) {
    print("Crop tapped: ${crop['crop_type']}");
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AnalysisDetailScreen(
          diseaseName: "${crop['crop_type']} - ${crop['health_status']}",
        ),
      ),
    );
  }

  Color _getHealthColor(String status) {
    switch (status.toLowerCase()) {
      case 'healthy':
        return Colors.green;
      case 'at-risk':
      case 'at_risk':
        return Colors.orange;
      case 'diseased':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Farms'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadFarms,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadFarms,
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
                                _errorMessage!,
                                style: TextStyle(color: Colors.orange.shade200),
                              ),
                            ),
                          ],
                        ),
                      ),
                    // Farms List
                    if (_farms.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Column(
                            children: [
                              Icon(Icons.agriculture, size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text(
                                'No farms found',
                                style: TextStyle(fontSize: 18, color: Colors.grey),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Add your first farm to get started',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ..._farms.map((farm) => Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ExpansionTile(
                          title: Text(
                            farm['name'] ?? 'Unknown Farm',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Location: ${farm['location'] ?? 'Not specified'}'),
                              Text('Area: ${farm['area']?.toStringAsFixed(1) ?? '0.0'} acres'),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.map),
                            onPressed: () => _navigateToMap(context, farm),
                          ),
                          children: [
                            if (_farmCrops[farm['id']]?.isNotEmpty ?? false)
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Crop Sections',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    ...(_farmCrops[farm['id']] ?? []).map((crop) => ListTile(
                                      leading: Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: _getHealthColor(crop['health_status'] ?? 'unknown').withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          Icons.eco,
                                          color: _getHealthColor(crop['health_status'] ?? 'unknown'),
                                        ),
                                      ),
                                      title: Text(
                                        crop['crop_type'] ?? 'Unknown',
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      subtitle: Text('Area: ${crop['area']?.toStringAsFixed(1) ?? '0.0'} acres'),
                                      trailing: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: _getHealthColor(crop['health_status'] ?? 'unknown'),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          crop['health_status'] ?? 'Unknown',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      onTap: () => _navigateToCropDetail(context, crop),
                                    )).toList(),
                                  ],
                                ),
                              )
                            else
                              const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Text(
                                  'No crop sections yet',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                          ],
                        ),
                      )).toList(),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddFarmScreen()),
          );
          // Reload farms if a new farm was added
          if (result == true) {
            _loadFarms();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
