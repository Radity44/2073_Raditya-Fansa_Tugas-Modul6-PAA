import 'package:flutter/material.dart';
import 'package:tugaspaamodul6/models/user_model.dart';
import 'package:tugaspaamodul6/services/user_service.dart';
import 'package:tugaspaamodul6/widgets/loading_indicator.dart';

class AdminUserScreen extends StatefulWidget {
  final bool isNested;
  const AdminUserScreen({super.key, this.isNested = false});

  @override
  State<AdminUserScreen> createState() => _AdminUserScreenState();
}

class _AdminUserScreenState extends State<AdminUserScreen> {
  List<UserModel> _users = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final users = await UserService.getAllUsers();
      if (mounted) {
        setState(() {
          _users = users;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleUserStatus(UserModel user) async {
    final newStatus = !user.isActive;
    
    // Konfirmasi sebelum menonaktifkan
    if (!newStatus) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Nonaktifkan Akun?'),
          content: Text('Apakah Anda yakin ingin menonaktifkan akun ${user.name}? Pengguna ini tidak akan bisa login lagi.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Nonaktifkan', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );

      if (confirm != true) return;
    }

    try {
      await UserService.updateUserStatus(user.id!, newStatus);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(newStatus ? 'Akun diaktifkan' : 'Akun dinonaktifkan'),
          backgroundColor: newStatus ? Colors.green : Colors.orange,
        ),
      );
      _fetchUsers(); // Refresh data
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.isNested
          ? null
          : AppBar(
              title: const Text('Kelola Pengguna'),
              backgroundColor: const Color(0xFF1A1A2E),
              foregroundColor: Colors.white,
            ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Memuat data pengguna...')
          : _errorMessage.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_errorMessage, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _fetchUsers,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    if (widget.isNested)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        color: const Color(0xFF1A1A2E),
                        child: const Text(
                          'Daftar Pengguna',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _fetchUsers,
                        child: _users.isEmpty
                            ? const Center(child: Text('Tidak ada pengguna'))
                            : ListView.builder(
                                itemCount: _users.length,
                                itemBuilder: (context, index) {
                                  final user = _users[index];
                                  final isAdmin = user.role == 'admin';

                                  return Card(
                                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: isAdmin ? Colors.blue.shade100 : Colors.grey.shade200,
                                        child: Icon(
                                          isAdmin ? Icons.admin_panel_settings : Icons.person,
                                          color: isAdmin ? Colors.blue : Colors.grey.shade700,
                                        ),
                                      ),
                                      title: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              user.name,
                                              style: const TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          if (!user.isActive)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.red.shade100,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: const Text(
                                                'Nonaktif',
                                                style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                        ],
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(user.email),
                                          if (user.phone != null) Text(user.phone!),
                                          const SizedBox(height: 4),
                                          Text('Role: ${user.role.toUpperCase()}', style: TextStyle(fontSize: 12, color: isAdmin ? Colors.blue : Colors.grey)),
                                        ],
                                      ),
                                      trailing: !isAdmin 
                                          ? Switch(
                                              value: user.isActive,
                                              onChanged: (value) => _toggleUserStatus(user),
                                              activeColor: Colors.green,
                                            )
                                          : null, // Jangan biarkan admin menonaktifkan admin lain untuk keamanan
                                      isThreeLine: true,
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
