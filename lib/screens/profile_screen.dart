import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ApiService _apiService = ApiService();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  Map<String, dynamic>? _userInfo;
  bool _isLoading = true;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    setState(() {
      _isLoading = true;
      _isOffline = false;
    });

    try {
      final user = _auth.currentUser;
      if (user != null) {
        final token = await user.getIdToken();
        _apiService.setAuthToken(token!);
        
        final userInfo = await _apiService.getCurrentUser();
        setState(() {
          _userInfo = userInfo;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading user info: $e');
      setState(() {
        _isLoading = false;
        _isOffline = true;
      });
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _auth.signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
        );
      }
    }
  }

  Future<void> _editDisplayName() async {
    final controller = TextEditingController(
      text: _userInfo?['display_name'] ?? '',
    );

    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Display Name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Display Name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newName != null && newName.isNotEmpty) {
      // TODO: Implement API call to update display name
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Name update feature coming soon'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final firebaseUser = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUserInfo,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Profile Picture
                  Center(
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.green.withValues(alpha: 0.2),
                        border: Border.all(color: Colors.green, width: 3),
                      ),
                      child: firebaseUser?.photoURL != null
                          ? ClipOval(
                              child: Image.network(
                                firebaseUser!.photoURL!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.person, size: 60, color: Colors.green),
                              ),
                            )
                          : const Icon(Icons.person, size: 60, color: Colors.green),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Display Name
                  Text(
                    _userInfo?['display_name'] ?? 
                    firebaseUser?.displayName ?? 
                    'User',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Email
                  if (firebaseUser?.email != null)
                    Text(
                      firebaseUser!.email!,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[400],
                      ),
                    ),

                  const SizedBox(height: 32),

                  // Offline Warning
                  if (_isOffline)
                    Card(
                      color: Colors.orange.withValues(alpha: 0.2),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            const Icon(Icons.cloud_off, color: Colors.orange),
                            const SizedBox(width: 12),
                            Expanded(
                              child: const Text(
                                'Backend offline. Limited profile data.',
                                style: TextStyle(color: Colors.orange),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (_isOffline) const SizedBox(height: 16),

                  // Account Information Card
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.person, color: Colors.green),
                          title: const Text('Display Name'),
                          subtitle: Text(
                            _userInfo?['display_name'] ?? 
                            firebaseUser?.displayName ?? 
                            'Not set',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: _editDisplayName,
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.email, color: Colors.green),
                          title: const Text('Email'),
                          subtitle: Text(
                            _userInfo?['email'] ?? 
                            firebaseUser?.email ?? 
                            'Not set',
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.phone, color: Colors.green),
                          title: const Text('Phone'),
                          subtitle: Text(
                            _userInfo?['phone_number'] ?? 
                            firebaseUser?.phoneNumber ?? 
                            'Not set',
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.fingerprint, color: Colors.green),
                          title: const Text('User ID'),
                          subtitle: Text(
                            _userInfo?['id']?.toString() ?? 'N/A',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.calendar_today, color: Colors.green),
                          title: const Text('Member Since'),
                          subtitle: Text(
                            _userInfo?['created_at'] != null
                                ? _formatDate(_userInfo!['created_at'])
                                : firebaseUser?.metadata.creationTime != null
                                    ? _formatDate(firebaseUser!.metadata.creationTime.toString())
                                    : 'Unknown',
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Action Buttons
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _logout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      icon: const Icon(Icons.logout),
                      label: const Text('Logout', style: TextStyle(fontSize: 16)),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // App Info
                  Card(
                    color: Colors.grey.withValues(alpha: 0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('App Version'),
                              Text('1.0.0', style: TextStyle(color: Colors.grey[400])),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Backend'),
                              Text(
                                _isOffline ? 'Offline' : 'Connected',
                                style: TextStyle(
                                  color: _isOffline ? Colors.red : Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'Unknown';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }
}
