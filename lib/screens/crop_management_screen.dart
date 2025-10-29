import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/api_service.dart';

class CropManagementScreen extends StatefulWidget {
  final int farmId;
  final String farmName;

  const CropManagementScreen({
    super.key,
    required this.farmId,
    required this.farmName,
  });

  @override
  State<CropManagementScreen> createState() => _CropManagementScreenState();
}

class _CropManagementScreenState extends State<CropManagementScreen> {
  final ApiService _apiService = ApiService();
  List<dynamic> _crops = [];
  bool _isLoading = true;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _loadCrops();
  }

  Future<void> _loadCrops() async {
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

      final crops = await _apiService.getCropSections(widget.farmId);
      setState(() {
        _crops = crops;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading crops: $e');
      setState(() {
        _isLoading = false;
        _isOffline = true;
      });
    }
  }

  Future<void> _addCrop() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _CropFormDialog(farmId: widget.farmId),
    );

    if (result != null) {
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          final token = await user.getIdToken();
          _apiService.setAuthToken(token!);
        }

        await _apiService.createCropSection(
          farmId: widget.farmId,
          cropType: result['cropType'],
          area: result['area'],
          plantingDate: result['plantingDate'],
          notes: result['notes'],
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Crop added successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        _loadCrops();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding crop: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteCrop(int cropId, String cropType) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Crop'),
        content: Text('Are you sure you want to delete $cropType?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          final token = await user.getIdToken();
          _apiService.setAuthToken(token!);
        }

        await _apiService.deleteCropSection(cropId);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Crop deleted successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        _loadCrops();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting crop: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Color _getHealthColor(String? healthStatus) {
    switch (healthStatus?.toLowerCase()) {
      case 'healthy':
        return Colors.green;
      case 'at_risk':
        return Colors.orange;
      case 'diseased':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getHealthIcon(String? healthStatus) {
    switch (healthStatus?.toLowerCase()) {
      case 'healthy':
        return Icons.check_circle;
      case 'at_risk':
        return Icons.warning;
      case 'diseased':
        return Icons.dangerous;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Crops - ${widget.farmName}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCrops,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : _isOffline
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.cloud_off, size: 64, color: Colors.orange),
                      const SizedBox(height: 16),
                      const Text(
                        'Backend offline',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text('Cannot load crops'),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _loadCrops,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _crops.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.agriculture, size: 64, color: Colors.grey[600]),
                          const SizedBox(height: 16),
                          const Text(
                            'No Crops Yet',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Add your first crop to ${widget.farmName}',
                            style: TextStyle(color: Colors.grey[400]),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: _addCrop,
                            icon: const Icon(Icons.add),
                            label: const Text('Add Crop'),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadCrops,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _crops.length,
                        itemBuilder: (context, index) {
                          final crop = _crops[index];
                          final healthColor = _getHealthColor(crop['health_status']);
                          final healthIcon = _getHealthIcon(crop['health_status']);

                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            child: InkWell(
                              onTap: () {
                                _showCropDetails(crop);
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 48,
                                          height: 48,
                                          decoration: BoxDecoration(
                                            color: healthColor.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Icon(
                                            healthIcon,
                                            color: healthColor,
                                            size: 28,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                crop['crop_type'] ?? 'Unknown',
                                                style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                crop['health_status'] ?? 'Unknown',
                                                style: TextStyle(
                                                  color: healthColor,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete, color: Colors.red),
                                          onPressed: () => _deleteCrop(
                                            crop['id'],
                                            crop['crop_type'],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    const Divider(height: 1),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        _buildInfoItem(
                                          Icons.landscape,
                                          'Area',
                                          '${crop['area'] ?? 'N/A'} acres',
                                        ),
                                        _buildInfoItem(
                                          Icons.calendar_today,
                                          'Planted',
                                          _formatDate(crop['planting_date']),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
      floatingActionButton: !_isOffline
          ? FloatingActionButton(
              onPressed: _addCrop,
              backgroundColor: Colors.green,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[400]),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[400],
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'N/A';
    }
  }

  void _showCropDetails(Map<String, dynamic> crop) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(24),
          child: ListView(
            controller: scrollController,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    crop['crop_type'] ?? 'Crop Details',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildDetailRow('Crop Type', crop['crop_type'] ?? 'N/A'),
              _buildDetailRow('Health Status', crop['health_status'] ?? 'Unknown'),
              _buildDetailRow('Area', '${crop['area'] ?? 'N/A'} acres'),
              _buildDetailRow('Planting Date', _formatDate(crop['planting_date'])),
              _buildDetailRow('Expected Harvest', _formatDate(crop['expected_harvest_date'])),
              if (crop['notes'] != null) ...[
                const SizedBox(height: 16),
                const Text(
                  'Notes',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  crop['notes'],
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _CropFormDialog extends StatefulWidget {
  final int farmId;

  const _CropFormDialog({required this.farmId});

  @override
  State<_CropFormDialog> createState() => _CropFormDialogState();
}

class _CropFormDialogState extends State<_CropFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cropTypeController = TextEditingController();
  final _areaController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _plantingDate;

  final List<String> _cropTypes = [
    'Rice',
    'Wheat',
    'Corn',
    'Cotton',
    'Sugarcane',
    'Coconut',
    'Arecanut',
    'Coffee',
    'Tea',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add New Crop'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Crop Type *',
                  border: OutlineInputBorder(),
                ),
                items: _cropTypes.map((type) {
                  return DropdownMenuItem(value: type, child: Text(type));
                }).toList(),
                onChanged: (value) {
                  _cropTypeController.text = value ?? '';
                },
                validator: (value) =>
                    value == null ? 'Please select a crop type' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _areaController,
                decoration: const InputDecoration(
                  labelText: 'Area (acres)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Planting Date'),
                subtitle: Text(
                  _plantingDate != null
                      ? '${_plantingDate!.day}/${_plantingDate!.month}/${_plantingDate!.year}'
                      : 'Not set',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() {
                      _plantingDate = date;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(context, {
                'cropType': _cropTypeController.text,
                'area': _areaController.text.isNotEmpty
                    ? double.tryParse(_areaController.text)
                    : null,
                'plantingDate': _plantingDate,
                'notes': _notesController.text.isNotEmpty
                    ? _notesController.text
                    : null,
              });
            }
          },
          child: const Text('Add Crop'),
        ),
      ],
    );
  }
}
