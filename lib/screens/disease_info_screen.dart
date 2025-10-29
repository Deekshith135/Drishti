import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/api_service.dart';

class DiseaseInfoScreen extends StatefulWidget {
  const DiseaseInfoScreen({super.key});

  @override
  State<DiseaseInfoScreen> createState() => _DiseaseInfoScreenState();
}

class _DiseaseInfoScreenState extends State<DiseaseInfoScreen> {
  final ApiService _apiService = ApiService();
  List<dynamic> _diseases = [];
  bool _isLoading = true;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _loadDiseases();
  }

  Future<void> _loadDiseases() async {
    setState(() {
      _isLoading = true;
      _isOffline = false;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final token = await user.getIdToken();
        _apiService.setAuthToken(token!);
      }

      final diseases = await _apiService.getDiseases();
      setState(() {
        _diseases = diseases;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading diseases: $e');
      setState(() {
        _isLoading = false;
        _isOffline = true;
        // Fallback to mock data
        _diseases = _getMockDiseases();
      });
    }
  }

  List<dynamic> _getMockDiseases() {
    return [
      {
        'id': 1,
        'name': 'Leaf Blight',
        'name_kannada': 'ಎಲೆ ಬೆಳೆಯ',
        'crop_types': 'Coconut',
        'symptoms': 'Yellowing and browning of leaves\nDark spots on leaf surface\nPremature leaf drop\nReduced fruit quality',
        'treatment': 'Apply copper-based fungicide\nRemove infected plant parts\nImprove air circulation\nAvoid overhead watering',
        'severity': 'High'
      },
    ];
  }

  void _handleListen(BuildContext context, String disease, String section) {
    print("Listen Tapped for $disease - $section");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Audio playback for $disease - $section would start here'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Color _getSeverityColor(String? severity) {
    switch (severity?.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.yellow;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Disease & Treatment Information'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDiseases,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Offline Warning
            if (_isOffline)
              Card(
                color: Colors.orange.withValues(alpha: 0.2),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_off, color: Colors.orange),
                      const SizedBox(width: 12),
                      Expanded(
                        child: const Text(
                          'Backend offline. Showing limited sample data. Pull to refresh.',
                          style: TextStyle(color: Colors.orange),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            
            if (_isOffline) const SizedBox(height: 8),
            
            // Header Info
            Card(
              color: Colors.red.withValues(alpha: 0.1),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Disease Information Library',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${_diseases.length} Diseases',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Comprehensive information about common plant diseases, their symptoms, and treatment methods.',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Disease List (Dynamic from API)
            ...List.generate(_diseases.length, (index) {
              final disease = _diseases[index];
              final severityColor = _getSeverityColor(disease['severity']);
              
              return Column(
                children: [
                  Card(
                    child: ExpansionTile(
                      title: Text(
                        '${disease['name']} ${disease['crop_types'] != null ? '- ${disease['crop_types']}' : ''}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      subtitle: disease['name_kannada'] != null
                          ? Text(
                              disease['name_kannada'],
                              style: const TextStyle(color: Colors.green),
                            )
                          : null,
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: severityColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.warning,
                          color: severityColor,
                          size: 24,
                        ),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Symptoms
                              if (disease['symptoms'] != null) ...[
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Symptoms',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => _handleListen(context, disease['name'], 'Symptoms'),
                                      icon: const Icon(Icons.volume_up, color: Colors.green),
                                      tooltip: 'ಕೇಳಿ (Listen)',
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  disease['symptoms'],
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    height: 1.5,
                                  ),
                                ),
                                if (disease['symptoms_kannada'] != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    disease['symptoms_kannada'],
                                    style: const TextStyle(
                                      color: Colors.green,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                              ],
                              
                              // Treatment
                              if (disease['treatment'] != null) ...[
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Treatment',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => _handleListen(context, disease['name'], 'Treatment'),
                                      icon: const Icon(Icons.volume_up, color: Colors.green),
                                      tooltip: 'ಕೇಳಿ (Listen)',
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  disease['treatment'],
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    height: 1.5,
                                  ),
                                ),
                                if (disease['treatment_kannada'] != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    disease['treatment_kannada'],
                                    style: const TextStyle(
                                      color: Colors.green,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                              ],
                              
                              // Prevention
                              if (disease['prevention'] != null) ...[
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Prevention',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => _handleListen(context, disease['name'], 'Prevention'),
                                      icon: const Icon(Icons.volume_up, color: Colors.green),
                                      tooltip: 'ಕೇಳಿ (Listen)',
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  disease['prevention'],
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    height: 1.5,
                                  ),
                                ),
                                if (disease['prevention_kannada'] != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    disease['prevention_kannada'],
                                    style: const TextStyle(
                                      color: Colors.green,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (index < _diseases.length - 1) const SizedBox(height: 12),
                ],
              );
            }),
            
            const SizedBox(height: 20),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      print("Search Disease Tapped");
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Disease search functionality would be implemented here'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.search),
                    label: const Text('Search Disease'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      print("Report New Disease Tapped");
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Disease reporting functionality would be implemented here'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.report),
                    label: const Text('Report New'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
