import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key});

  void _showSnackBar(BuildContext context, String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context,
      UserService service,
      UserModel user,
      ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Xóa hồ sơ "${user.fullName}" khỏi Realtime Database?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await service.deleteUserProfile(user.id);
      if (context.mounted) {
        _showSnackBar(context, 'Đã xóa ${user.fullName}.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = UserService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý người dùng (Admin)'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Đăng xuất',
            onPressed: () => service.signOut(),
          ),
        ],
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: service.getAllUsersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Lỗi tải danh sách: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final users = snapshot.data ?? [];
          if (users.isEmpty) {
            return const Center(child: Text('Chưa có người dùng nào.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final isBlocked = user.status == 'Blocked';
              final isAdmin = user.role == 'Admin';

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: isBlocked
                                ? Colors.grey
                                : (isAdmin ? Colors.deepOrange : Colors.indigo),
                            child: Text(
                              user.fullName.isNotEmpty
                                  ? user.fullName[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.fullName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(user.email),
                                Text('SĐT: ${user.phone}'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Chip(label: Text('Role: ${user.role}')),
                          Chip(
                            label: Text(user.status),
                            backgroundColor: isBlocked
                                ? Colors.red.shade100
                                : Colors.green.shade100,
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.swap_horiz, size: 18),
                            label: Text(isAdmin ? 'Hạ User' : 'Lên Admin'),
                            onPressed: () async {
                              await service.updateUserRole(
                                user.id,
                                isAdmin ? 'User' : 'Admin',
                              );
                              if (context.mounted) {
                                _showSnackBar(
                                    context, 'Đã đổi vai trò ${user.fullName}');
                              }
                            },
                          ),
                          ActionChip(
                            avatar: Icon(
                              isBlocked ? Icons.lock_open : Icons.block,
                              size: 18,
                              color: isBlocked ? Colors.green : Colors.orange,
                            ),
                            label: Text(isBlocked ? 'Mở khóa' : 'Khóa'),
                            onPressed: () async {
                              await service.updateUserStatus(
                                user.id,
                                isBlocked ? 'Active' : 'Blocked',
                              );
                              if (context.mounted) {
                                _showSnackBar(
                                  context,
                                  isBlocked
                                      ? 'Đã mở khóa ${user.fullName}'
                                      : 'Đã khóa ${user.fullName}',
                                );
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            tooltip: 'Xóa hồ sơ',
                            onPressed: () =>
                                _confirmDelete(context, service, user),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}