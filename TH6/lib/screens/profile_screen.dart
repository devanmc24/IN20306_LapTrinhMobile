import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';
import 'user_management_screen.dart';

class ProfileScreen extends StatelessWidget {
  final String uid;
  const ProfileScreen({super.key, required this.uid});

  void _showSnackBar(BuildContext context, String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, UserModel user) {
    final nameCtrl = TextEditingController(text: user.fullName);
    final phoneCtrl = TextEditingController(text: user.phone);
    final service = UserService();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cập nhật thông tin'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Họ và tên'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Số điện thoại'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await service.updateUserProfile(
                  uid: user.id,
                  fullName: nameCtrl.text,
                  phone: phoneCtrl.text,
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  _showSnackBar(context, 'Đã cập nhật hồ sơ!');
                }
              } catch (e) {
                if (context.mounted) {
                  _showSnackBar(context, 'Lỗi: $e', isError: true);
                }
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final passCtrl = TextEditingController();
    final service = UserService();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đổi mật khẩu'),
        content: TextField(
          controller: passCtrl,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Mật khẩu mới (tối thiểu 6 ký tự)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (passCtrl.text.length < 6) {
                _showSnackBar(context, 'Mật khẩu tối thiểu 6 ký tự.',
                    isError: true);
                return;
              }
              try {
                await service.changePassword(passCtrl.text);
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  _showSnackBar(context, 'Đổi mật khẩu thành công!');
                }
              } on FirebaseAuthException catch (e) {
                if (context.mounted) {
                  _showSnackBar(context, service.getAuthErrorMessage(e),
                      isError: true);
                }
              } catch (e) {
                if (context.mounted) {
                  _showSnackBar(context, 'Lỗi: $e', isError: true);
                }
              }
            },
            child: const Text('Cập nhật'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = UserService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ cá nhân'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Đăng xuất',
            onPressed: () => service.signOut(),
          ),
        ],
      ),
      body: StreamBuilder<UserModel?>(
        stream: service.getUserStream(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Lỗi tải dữ liệu: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red)),
            );
          }

          final user = snapshot.data;
          if (user == null) {
            return const Center(
              child: Text('Không tìm thấy dữ liệu hồ sơ người dùng.'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor:
                user.role == 'Admin' ? Colors.deepOrange : Colors.indigo,
                child: Text(
                  user.fullName.isNotEmpty
                      ? user.fullName[0].toUpperCase()
                      : '?',
                  style: const TextStyle(fontSize: 32, color: Colors.white),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user.fullName,
                textAlign: TextAlign.center,
                style:
                const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  Chip(label: Text('Vai trò: ${user.role}')),
                  Chip(
                    label: Text('Trạng thái: ${user.status}'),
                    backgroundColor: user.status == 'Active'
                        ? Colors.green.shade100
                        : Colors.red.shade100,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.email),
                      title: const Text('Email'),
                      subtitle: Text(user.email),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.phone),
                      title: const Text('Số điện thoại'),
                      subtitle: Text(user.phone),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('Ngày tạo'),
                      subtitle: Text(user.createdAt),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () => _showEditProfileDialog(context, user),
                icon: const Icon(Icons.edit),
                label: const Text('Cập nhật thông tin cá nhân'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _showChangePasswordDialog(context),
                icon: const Icon(Icons.lock_reset),
                label: const Text('Đổi mật khẩu'),
              ),
              if (user.role == 'Admin') ...[
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const UserManagementScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.admin_panel_settings),
                  label: const Text('Quản lý danh sách User (Admin)'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}