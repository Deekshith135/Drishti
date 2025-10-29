import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/api_service.dart';

class FertilizerScreen extends StatefulWidget {
  const FertilizerScreen({super.key});

  @override
  State<FertilizerScreen> createState() => _FertilizerScreenState();
}

class _FertilizerScreenState extends State<FertilizerScreen> {
  final ApiService _apiService = ApiService();
  List<dynamic> _fertilizers = [];
  List<dynamic> _suppliers = [];
  bool _isLoading = true;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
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

      final fertilizers = await _apiService.getFertilizers();
      final suppliers = await _apiService.getSuppliers();
      
      setState(() {
        _fertilizers = fertilizers;
        _suppliers = suppliers;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading fertilizers: $e');
      setState(() {
        _isLoading = false;
        _isOffline = true;
        _fertilizers = _getMockFertilizers();
      });
    }
  }

  List<Map<String, String>> _getMockFertilizers() {
    return [
      {
        'name': 'Copper Oxychloride',
        'kannada': 'Copper Oxychloride',
        'description': 'Fungicide for disease control',
        'amount': '1 bag per crop needed',
      },
      {
        'name': 'NPK 15:15:15',
        'kannada': 'NPK 15:15:15',
        'description': 'Balanced fertilizer for plant nutrition',
        'amount': '1 bag per crop needed',
      },
      {
        'name': 'Organic Compost',
        'kannada': 'Organic Compost',
        'description': 'Natural soil enrichment',
        'amount': '1 bag per crop needed',
      },
      {
        'name': 'Trichoderma',
        'kannada': 'Trichoderma',
        'description': 'Bio-fungicide for soil health',
        'amount': '1 bag per crop needed',
      },
      {
        'name': 'Potash',
        'kannada': 'Potash',
        'description': 'Potassium supplement for flowering',
        'amount': '1 bag per crop needed',
      },
      {
        'name': 'Organic Manure',
        'kannada': 'Organic Manure',
        'description': 'Natural fertilizer for soil fertility',
        'amount': '1 bag per crop needed',
      },
    ];
  }

  void _showSuppliers() {
    if (_isOffline || _suppliers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Supplier information unavailable. Connect to backend.'),
        ),
      );
      return;
    }
    
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Nearby Suppliers',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _suppliers.length,
                itemBuilder: (context, index) {
                  final supplier = _suppliers[index];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.store, color: Colors.green),
                      title: Text(supplier['name'] ?? 'Unknown'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (supplier['phone'] != null)
                            Text('📞 ${supplier['phone']}'),
                          if (supplier['address'] != null)
                            Text('📍 ${supplier['address']}'),
                          if (supplier['rating'] != null)
                            Text('⭐ ${supplier['rating']}/5'),
                        ],
                      ),
                      trailing: supplier['phone'] != null
                          ? IconButton(
                              icon: const Icon(Icons.phone, color: Colors.green),
                              onPressed: () {
                                // TODO: Implement phone call
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Calling ${supplier['name']}...')),
                                );
                              },
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Required Fertilizers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : Padding(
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
                          'Backend offline. Showing sample data.',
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
              color: Colors.green.withValues(alpha: 0.1),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Fertilizer Recommendations',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${_fertilizers.length} Items',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Based on your crop analysis, here are the recommended fertilizers for optimal plant health:',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Fertilizer List
            Expanded(
              child: ListView.builder(
                itemCount: _fertilizers.length,
                itemBuilder: (context, index) {
                  final fertilizer = _fertilizers[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.eco,
                          color: Colors.green,
                          size: 30,
                        ),
                      ),
                      title: Text(
                        fertilizer['name'] ?? fertilizer['name'] ?? 'Unknown',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (fertilizer['name_kannada'] != null)
                            Text(
                              fertilizer['name_kannada'],
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          const SizedBox(height: 4),
                          if (fertilizer['type'] != null)
                            Text(
                              'Type: ${fertilizer['type']}',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          if (fertilizer['composition'] != null)
                            Text(
                              fertilizer['composition'],
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          const SizedBox(height: 4),
                          if (fertilizer['price_per_unit'] != null && fertilizer['unit'] != null)
                            Text(
                              '₹${fertilizer['price_per_unit']}/${fertilizer['unit']}',
                              style: const TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          if (fertilizer['dosage'] != null)
                            Text(
                              'Dosage: ${fertilizer['dosage']}',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                      trailing: IconButton(
                        onPressed: () {
                          print("Fertilizer info tapped: ${fertilizer['name']}");
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('More info about ${fertilizer['name']}'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.info_outline, color: Colors.green),
                      ),
                      onTap: () {
                        print("Fertilizer selected: ${fertilizer['name']}");
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${fertilizer['name'] ?? fertilizer['name']} selected'),
                            action: SnackBarAction(
                              label: 'View Cart',
                              onPressed: () {
                                print("View Cart Tapped");
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            
            // Action Buttons
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      print("Order Fertilizers Tapped");
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Order functionality would be implemented here'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.shopping_cart),
                    label: const Text('Order All'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _showSuppliers,
                    icon: const Icon(Icons.location_on),
                    label: Text('Find Suppliers${_suppliers.isNotEmpty ? ' (${_suppliers.length})' : ''}'),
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
