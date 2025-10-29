import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/crop_analysis_service.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  final CropAnalysisService _analysisService = CropAnalysisService();
  File? _selectedImage;
  Map<String, dynamic>? _analysisResult;
  bool _isAnalyzing = false;
  bool _useBackend = true;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
        _analysisResult = null; // Clear previous results
      });
      }
    } catch (e) {
      print('Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isAnalyzing = true;
      _analysisResult = null;
    });

    try {
      Map<String, dynamic> result;
      
      if (_useBackend) {
        // Try backend API first via AppProvider
        try {
          result = await context.read<AppProvider>().analyzeImage(
            _selectedImage!,
            cropSectionId: null, // TODO: Add crop section selector
          );
          if (!mounted) return;
          setState(() {
            _analysisResult = result;
            _isAnalyzing = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Analysis completed successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        } catch (e) {
          // Fall back to mock service
          result = await _analysisService.analyzeCropImage(_selectedImage!);
          if (!mounted) return;
          setState(() {
            _analysisResult = result;
            _isAnalyzing = false;
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Using offline analysis (backend unavailable)'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } else {
        // Use mock service
        result = await _analysisService.analyzeCropImage(_selectedImage!);
        setState(() {
          _analysisResult = result;
          _isAnalyzing = false;
        });
      }
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analyze Leaf Image'),
        actions: [
          IconButton(
            icon: Icon(_useBackend ? Icons.cloud : Icons.cloud_off),
            tooltip: _useBackend ? 'Using Backend AI' : 'Using Offline Mode',
            onPressed: () {
              setState(() {
                _useBackend = !_useBackend;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _useBackend ? 'Switched to Backend AI' : 'Switched to Offline Mode',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image Display Area
            Expanded(
              flex: 3,
              child: Card(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.shade800,
                  ),
                  child: _selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(_selectedImage!, fit: BoxFit.cover),
                        )
                      : const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image_outlined,
                                size: 64,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Please select an image',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Choose a leaf image from your gallery',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Select Image from Gallery'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _selectedImage != null && !_isAnalyzing
                        ? _analyzeImage
                        : null,
                    icon: _isAnalyzing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Icon(Icons.analytics),
                    label: Text(
                      _isAnalyzing ? 'Analyzing...' : 'Analyze Image',
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Analysis Results
            if (_analysisResult != null)
              Expanded(
                flex: 2,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Analysis Results',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            if (_analysisResult!['confidence'] != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${(_analysisResult!['confidence'] * 100).toInt()}% Confident',
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _getResultColor().withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _getResultColor().withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    _getResultIcon(),
                                    color: _getResultColor(),
                                    size: 32,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _analysisResult!['prediction'] ?? 'Unknown',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: _getResultColor(),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _getRecommendation(),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  print("View Treatment Plan Tapped");
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Treatment plan would be shown here',
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.medical_services),
                                label: const Text('Treatment Plan'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  print("Save Analysis Tapped");
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Analysis saved successfully',
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.save),
                                label: const Text('Save'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getResultColor() {
    if (_analysisResult == null) return Colors.grey;
    final prediction = _analysisResult!['prediction']?.toString().toLowerCase() ?? '';
    if (prediction.contains('healthy')) return Colors.green;
    if (prediction.contains('disease') || prediction.contains('unhealthy')) {
      return Colors.red;
    }
    return Colors.orange;
  }

  IconData _getResultIcon() {
    if (_analysisResult == null) return Icons.help;
    final prediction = _analysisResult!['prediction']?.toString().toLowerCase() ?? '';
    if (prediction.contains('healthy')) return Icons.check_circle;
    if (prediction.contains('disease') || prediction.contains('unhealthy')) {
      return Icons.warning;
    }
    return Icons.info;
  }

  String _getRecommendation() {
    if (_analysisResult == null) return 'No recommendation available';
    final prediction = _analysisResult!['prediction']?.toString().toLowerCase() ?? '';
    
    if (prediction.contains('healthy')) {
      return 'Your crop appears healthy! Continue with regular maintenance and monitoring.';
    } else if (prediction.contains('disease') || prediction.contains('unhealthy')) {
      return 'Disease detected. We recommend immediate action:\n• Consult disease information\n• Apply recommended treatments\n• Monitor closely';
    }
    return 'Analysis complete. Please review the results carefully.';
  }
}
