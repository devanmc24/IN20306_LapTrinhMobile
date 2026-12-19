import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Thẻ Hồ Sơ Cá Nhân',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3949AB)),
        useMaterial3: true,
      ),
      home: const ProfileCardPage(),
    );
  }
}

class ProfileCardPage extends StatelessWidget {
  const ProfileCardPage({super.key});

  // Thay đổi các thông tin cá nhân tại đây
  final String fullName = 'Huỳnh Trí Thành';
  final String studentMajor = 'Sinh viên Công nghệ thông tin';
  final String studentId = 'MSSV: 0024416583';
  final String studentBio =
      'Đam mê lập trình ứng dụng di động đa nền tảng với Flutter và thiết kế giao diện tối giản, tinh tế.';
  final String studentEmail = '0024416583@student.dthu.edu.vn';
  final String studentPhone = '0939375097';
  final String studentLocation = 'Cần Thơ, Việt Nam';
  final String avatarImageUrl = 'https://tse4.mm.bing.net/th/id/OIP.U7FpC2gp_eSqRfQXiQAXLgHaHa?r=0&rs=1&pid=ImgDetMain&o=7&rm=3';

  @override
  Widget build(BuildContext context) {
    const Color primaryAccent = Color(0xFF3949AB);
    const Color headingTextColor = Color(0xFF1A2332);
    const Color bodyTextColor = Color(0xFF5A667A);
    const Color softSurfaceColor = Color(0xFFF3F5FC);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFEEF2FF),
              Color(0xFFE0E7FF),
              Color(0xFFF5F3FF),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color(0xFFE3E8F5),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: primaryAccent.withValues(alpha: 0.14),
                        blurRadius: 32,
                        spreadRadius: 0,
                        offset: const Offset(0, 14),
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 32,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Ảnh đại diện dạng tròn dùng Image.network
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF5C6BC0), Color(0xFF7E57C2)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: primaryAccent.withValues(alpha: 0.22),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Container(
                            width: 112,
                            height: 112,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                            padding: const EdgeInsets.all(3),
                            child: ClipOval(
                              child: Image.network(
                                avatarImageUrl,
                                width: 106,
                                height: 106,
                                fit: BoxFit.cover,
                                loadingBuilder: (
                                  context,
                                  child,
                                  loadingProgress,
                                ) {
                                  if (loadingProgress == null) return child;
                                  return const Center(
                                    child: SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                      ),
                                    ),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: softSurfaceColor,
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.person_rounded,
                                      size: 52,
                                      color: primaryAccent,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Họ và tên
                        Text(
                          fullName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: headingTextColor,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Ngành học / Vai trò
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: softSurfaceColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            studentMajor,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: primaryAccent,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Mã số sinh viên
                        Text(
                          studentId,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: bodyTextColor,
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Giới thiệu ngắn
                        Text(
                          studentBio,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.55,
                            color: bodyTextColor,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Đường phân cách nhẹ
                        Container(
                          height: 1,
                          width: double.infinity,
                          color: const Color(0xFFE8ECF4),
                        ),
                        const SizedBox(height: 20),

                        // Thông tin liên hệ
                        _buildInfoRow(
                          icon: Icons.email_outlined,
                          infoText: studentEmail,
                          accentColor: primaryAccent,
                          textColor: headingTextColor,
                          backgroundColor: softSurfaceColor,
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          icon: Icons.phone_outlined,
                          infoText: studentPhone,
                          accentColor: primaryAccent,
                          textColor: headingTextColor,
                          backgroundColor: softSurfaceColor,
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          icon: Icons.location_on_outlined,
                          infoText: studentLocation,
                          accentColor: primaryAccent,
                          textColor: headingTextColor,
                          backgroundColor: softSurfaceColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String infoText,
    required Color accentColor,
    required Color textColor,
    required Color backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: accentColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              infoText,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
