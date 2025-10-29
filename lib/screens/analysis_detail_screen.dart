import 'package:flutter/material.dart';

class AnalysisDetailScreen extends StatelessWidget {
  final String diseaseName;
  
  const AnalysisDetailScreen({
    super.key,
    required this.diseaseName,
  });

  void _handleListen(BuildContext context, String section) {
    print("Listen Tapped for $section");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Audio playback for $section would start here'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(diseaseName),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Symptoms Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Symptoms',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          onPressed: () => _handleListen(context, 'Symptoms'),
                          icon: const Icon(Icons.volume_up, color: Colors.green),
                          tooltip: 'Listen',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '• Yellowing and browning of leaves\n'
                      '• Dark spots on leaf surface\n'
                      '• Premature leaf drop\n'
                      '• Reduced fruit quality\n'
                      '• Stunted growth in severe cases',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Treatment Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Treatment',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          onPressed: () => _handleListen(context, 'Treatment'),
                          icon: const Icon(Icons.volume_up, color: Colors.green),
                          tooltip: 'Listen',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '1. Remove and destroy infected plant parts\n'
                      '2. Apply copper-based fungicide every 15 days\n'
                      '3. Improve air circulation around plants\n'
                      '4. Avoid overhead watering\n'
                      '5. Maintain proper plant spacing\n'
                      '6. Apply organic compost to boost plant immunity',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Required Fertilizers Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Required Fertilizers',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Recommended fertilizers for treatment and prevention:',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...['Copper Oxychloride', 'NPK 15:15:15', 'Organic Compost', 'Trichoderma']
                        .map((fertilizer) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4.0),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.eco,
                                    color: Colors.green,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    fertilizer,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            )),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Prevention Tips
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Prevention Tips',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '• Regular monitoring of plant health\n'
                      '• Proper irrigation management\n'
                      '• Timely pruning and maintenance\n'
                      '• Use of disease-resistant varieties\n'
                      '• Maintain clean farming practices',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      print("Treatment Plan Tapped");
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Treatment plan would be generated here'),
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
                      print("Schedule Treatment Tapped");
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Treatment scheduling would be implemented here'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.schedule),
                    label: const Text('Schedule'),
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
