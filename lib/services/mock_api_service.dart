// Mock API Service - Returns dummy data when backend is unavailable
// This allows the app to work without a real backend server

class MockApiService {
  // Simulate API delay
  Future<void> _delay() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  // Dashboard Stats
  Future<Map<String, dynamic>> getDashboardStats() async {
    await _delay();
    return {
      'total_farms': 3,
      'total_crops': 8,
      'healthy_crops': 5,
      'at_risk_crops': 2,
      'diseased_crops': 1,
      'recent_analyses': 12,
      'total_area': 25.5,
      'active_alerts': 1,
    };
  }

  // Farms List
  Future<List<Map<String, dynamic>>> getFarms() async {
    await _delay();
    return [
      {
        'id': 1,
        'name': 'Green Valley Farm',
        'location': 'Bangalore North',
        'area': 10.5,
        'latitude': 13.0827,
        'longitude': 77.5877,
        'crops_count': 3,
        'created_at': DateTime.now().subtract(const Duration(days: 90)).toIso8601String(),
      },
      {
        'id': 2,
        'name': 'Sunrise Plantation',
        'location': 'Mysore Road',
        'area': 8.0,
        'latitude': 12.9716,
        'longitude': 77.5946,
        'crops_count': 2,
        'created_at': DateTime.now().subtract(const Duration(days: 60)).toIso8601String(),
      },
      {
        'id': 3,
        'name': 'Organic Fields',
        'location': 'Whitefield',
        'area': 7.0,
        'latitude': 12.9698,
        'longitude': 77.7500,
        'crops_count': 3,
        'created_at': DateTime.now().subtract(const Duration(days: 30)).toIso8601String(),
      },
    ];
  }

  // Crop Sections
  Future<List<Map<String, dynamic>>> getCropSections(int farmId) async {
    await _delay();
    return [
      {
        'id': 1,
        'farm_id': farmId,
        'crop_type': 'Tomato',
        'area': 2.5,
        'health_status': 'Healthy',
        'planting_date': DateTime.now().subtract(const Duration(days: 45)).toIso8601String(),
        'expected_harvest_date': DateTime.now().add(const Duration(days: 30)).toIso8601String(),
        'notes': 'Growing well, regular watering',
      },
      {
        'id': 2,
        'farm_id': farmId,
        'crop_type': 'Potato',
        'area': 3.0,
        'health_status': 'At Risk',
        'planting_date': DateTime.now().subtract(const Duration(days: 60)).toIso8601String(),
        'expected_harvest_date': DateTime.now().add(const Duration(days: 15)).toIso8601String(),
        'notes': 'Showing signs of blight, needs attention',
      },
      {
        'id': 3,
        'farm_id': farmId,
        'crop_type': 'Rice',
        'area': 5.0,
        'health_status': 'Healthy',
        'planting_date': DateTime.now().subtract(const Duration(days: 75)).toIso8601String(),
        'expected_harvest_date': DateTime.now().add(const Duration(days: 45)).toIso8601String(),
        'notes': 'Excellent condition',
      },
    ];
  }

  // Recent Analyses
  Future<List<Map<String, dynamic>>> getAnalyses({int limit = 50}) async {
    await _delay();
    return [
      {
        'id': 1,
        'crop_type': 'Tomato',
        'disease_detected': 'Early Blight',
        'confidence': 0.87,
        'severity': 'Medium',
        'created_at': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
        'recommendations': [
          'Remove affected leaves',
          'Apply fungicide',
          'Improve air circulation',
        ],
      },
      {
        'id': 2,
        'crop_type': 'Potato',
        'disease_detected': 'Late Blight',
        'confidence': 0.92,
        'severity': 'High',
        'created_at': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
        'recommendations': [
          'Immediate fungicide treatment',
          'Remove severely affected plants',
          'Monitor closely',
        ],
      },
      {
        'id': 3,
        'crop_type': 'Rice',
        'disease_detected': 'Healthy',
        'confidence': 0.95,
        'severity': 'None',
        'created_at': DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
        'recommendations': [
          'Continue regular care',
          'Maintain current watering schedule',
        ],
      },
    ];
  }

  // Diseases List
  Future<List<Map<String, dynamic>>> getDiseases() async {
    await _delay();
    return [
      {
        'id': 1,
        'name': 'Early Blight',
        'crops_affected': ['Tomato', 'Potato'],
        'description': 'Fungal disease causing dark spots on leaves',
        'symptoms': ['Dark spots with concentric rings', 'Yellowing leaves', 'Premature leaf drop'],
        'treatments': ['Fungicide application', 'Remove affected leaves', 'Improve air circulation'],
        'prevention': ['Crop rotation', 'Proper spacing', 'Mulching'],
      },
      {
        'id': 2,
        'name': 'Late Blight',
        'crops_affected': ['Potato', 'Tomato'],
        'description': 'Severe fungal disease that can destroy entire crops',
        'symptoms': ['Water-soaked spots', 'White mold on underside', 'Rapid spread'],
        'treatments': ['Immediate fungicide', 'Remove infected plants', 'Destroy debris'],
        'prevention': ['Resistant varieties', 'Proper drainage', 'Avoid overhead watering'],
      },
      {
        'id': 3,
        'name': 'Powdery Mildew',
        'crops_affected': ['Various crops'],
        'description': 'White powdery coating on leaves',
        'symptoms': ['White powder on leaves', 'Leaf curling', 'Stunted growth'],
        'treatments': ['Sulfur-based fungicides', 'Neem oil spray', 'Remove affected parts'],
        'prevention': ['Good air circulation', 'Avoid overhead watering', 'Proper spacing'],
      },
    ];
  }

  // Fertilizers List
  Future<List<Map<String, dynamic>>> getFertilizers() async {
    await _delay();
    return [
      {
        'id': 1,
        'name': 'NPK 19-19-19',
        'type': 'Chemical',
        'composition': {'nitrogen': 19, 'phosphorus': 19, 'potassium': 19},
        'suitable_for': ['Vegetables', 'Fruits', 'Flowers'],
        'application_rate': '2-3 kg per acre',
        'price_range': '₹500-700 per 50kg',
      },
      {
        'id': 2,
        'name': 'Organic Compost',
        'type': 'Organic',
        'composition': {'organic_matter': 40, 'nitrogen': 2, 'phosphorus': 1},
        'suitable_for': ['All crops'],
        'application_rate': '5-10 tons per acre',
        'price_range': '₹3000-5000 per ton',
      },
      {
        'id': 3,
        'name': 'Urea (46-0-0)',
        'type': 'Chemical',
        'composition': {'nitrogen': 46, 'phosphorus': 0, 'potassium': 0},
        'suitable_for': ['Cereals', 'Vegetables'],
        'application_rate': '100-150 kg per acre',
        'price_range': '₹300-400 per 45kg',
      },
    ];
  }

  // Suppliers List
  Future<List<Map<String, dynamic>>> getSuppliers({
    double? latitude,
    double? longitude,
  }) async {
    await _delay();
    return [
      {
        'id': 1,
        'name': 'Green Agro Supplies',
        'type': 'Fertilizers & Seeds',
        'location': 'Yeshwanthpur, Bangalore',
        'distance_km': 5.2,
        'phone': '+919876543210',
        'rating': 4.5,
        'products': ['NPK Fertilizers', 'Organic Compost', 'Pesticides'],
      },
      {
        'id': 2,
        'name': 'Farm Fresh Equipment',
        'type': 'Tools & Machinery',
        'location': 'Rajajinagar, Bangalore',
        'distance_km': 7.8,
        'phone': '+919876543211',
        'rating': 4.2,
        'products': ['Tractors', 'Sprayers', 'Hand tools'],
      },
      {
        'id': 3,
        'name': 'Organic Harvest Store',
        'type': 'Organic Inputs',
        'location': 'Jayanagar, Bangalore',
        'distance_km': 12.5,
        'phone': '+919876543212',
        'rating': 4.7,
        'products': ['Organic Seeds', 'Bio-fertilizers', 'Natural Pesticides'],
      },
    ];
  }

  // Analytics Data
  Future<Map<String, dynamic>> getAnalytics() async {
    await _delay();
    return {
      'crop_health_trend': [
        {'date': '2025-01-01', 'healthy': 80, 'at_risk': 15, 'diseased': 5},
        {'date': '2025-01-15', 'healthy': 75, 'at_risk': 20, 'diseased': 5},
        {'date': '2025-02-01', 'healthy': 70, 'at_risk': 22, 'diseased': 8},
        {'date': '2025-02-15', 'healthy': 68, 'at_risk': 25, 'diseased': 7},
        {'date': '2025-03-01', 'healthy': 72, 'at_risk': 20, 'diseased': 8},
      ],
      'disease_distribution': {
        'Early Blight': 35,
        'Late Blight': 25,
        'Powdery Mildew': 20,
        'Leaf Spot': 15,
        'Other': 5,
      },
      'yield_prediction': {
        'expected_tons': 45.5,
        'confidence': 0.82,
        'harvest_date': DateTime.now().add(const Duration(days: 60)).toIso8601String(),
      },
    };
  }
}
