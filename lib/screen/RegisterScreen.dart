import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../bloc/app_bloc.dart';
import '../bloc/app_event.dart';
import '../bloc/app_state.dart';
import '../service/api_service.dart'; // Add import for ApiService
import 'HomeScreen.dart';
import 'LoginScreens.dart'; // Fix import typo
import 'intro_screen.dart';
import 'AssignedToursScreen.dart'; // Add import for role-based navigation

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _tenDangNhapController = TextEditingController();
  final TextEditingController _hoTenController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _soDienThoaiController = TextEditingController();
  final TextEditingController _matKhauController = TextEditingController();
  final TextEditingController _confirmMatKhauController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  Future<void> _handleGoogleSignIn() async {
    try {
      print('Starting Google Sign-In');
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      print('Google User: $googleUser');
      if (googleUser == null) {
        print('User canceled Google Sign-In');
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final String? idToken = googleAuth.idToken;
      print('ID Token: $idToken');
      if (idToken == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể lấy ID Token từ Google')),
        );
        return;
      }

      // Call API to register/login with Google
      final result = await ApiService().googleSignIn(
        idToken: idToken,
        ten_dang_nhap: _tenDangNhapController.text.trim().isNotEmpty
            ? _tenDangNhapController.text.trim()
            : null,
        ho_ten: _hoTenController.text.trim().isNotEmpty
            ? _hoTenController.text.trim()
            : null,
        so_dien_thoai: _soDienThoaiController.text.trim().isNotEmpty
            ? _soDienThoaiController.text.trim()
            : null,
        isRegister: true,
      );

      final token = result['token'] ?? result['access_token'];
      final userId = int.tryParse(result['user']?['nguoi_dung_id']?.toString() ?? '0') ?? 0;
      final tenDangNhap = result['user']?['ten_dang_nhap']?.toString() ?? googleUser.email;
      final hoTen = result['user']?['ho_ten']?.toString() ?? googleUser.displayName ?? '';
      final email = result['user']?['email']?.toString() ?? googleUser.email;
      final soDienThoai = result['user']?['so_dien_thoai']?.toString() ?? '';
      final vaiTro = result['user']?['vai_tro']?.toString() ?? 'KhachHang';

      if (token != null && userId != 0) {
        print('Dispatching GoogleSignInEvent with userId: $userId, vaiTro: $vaiTro');
        context.read<AppBloc>().add(GoogleSignInEvent(
          userId: userId,
          token: token,
          ten_dang_nhap: tenDangNhap,
          ho_ten: hoTen,
          email: email,
          so_dien_thoai: soDienThoai,
          vai_tro: vaiTro,
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dữ liệu Google Sign-In không hợp lệ')),
        );
      }
    } catch (e) {
      print('Google Sign-In Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi đăng ký Google: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const IntroScreen()),
                      );
                    },
                  ),
                  const Text(
                    'Đăng ký',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 50),
              BlocListener<AppBloc, AppState>(
                listener: (context, state) {
                  if (state is AuthAuthenticated) {
                    print('Navigating with role: ${state.vai_tro}');
                    final destination = state.vai_tro == 'HuongDanVien'
                        ? const AssignedToursScreen()
                        : const HomeScreen();
                    Navigator.pushReplacement(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) => destination,
                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                          return FadeTransition(opacity: animation, child: child);
                        },
                        transitionDuration: const Duration(milliseconds: 300),
                      ),
                    );
                  } else if (state is AuthError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.message)),
                    );
                  }
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _tenDangNhapController,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.person, color: Colors.grey[600]),
                        hintText: 'Tên đăng nhập',
                        filled: true,
                        fillColor: Colors.grey[200],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _hoTenController,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.person_outline, color: Colors.grey[600]),
                        hintText: 'Họ và tên',
                        filled: true,
                        fillColor: Colors.grey[200],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.email, color: Colors.grey[600]),
                        hintText: 'Email',
                        filled: true,
                        fillColor: Colors.grey[200],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _soDienThoaiController,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.phone, color: Colors.grey[600]),
                        hintText: 'Số điện thoại',
                        filled: true,
                        fillColor: Colors.grey[200],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _matKhauController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.lock, color: Colors.grey[600]),
                        hintText: 'Mật khẩu',
                        filled: true,
                        fillColor: Colors.grey[200],
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off : Icons.visibility,
                            color: Colors.grey[600],
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _confirmMatKhauController,
                      obscureText: _obscureConfirmPassword,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.lock_outline, color: Colors.grey[600]),
                        hintText: 'Xác nhận mật khẩu',
                        filled: true,
                        fillColor: Colors.grey[200],
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                            color: Colors.grey[600],
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureConfirmPassword = !_obscureConfirmPassword;
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: () {
                        if (_matKhauController.text != _confirmMatKhauController.text) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Mật khẩu xác nhận không khớp')),
                          );
                          return;
                        }
                        context.read<AppBloc>().add(RegisterEvent(
                          ten_dang_nhap: _tenDangNhapController.text.trim(),
                          ho_ten: _hoTenController.text.trim(),
                          email: _emailController.text.trim(),
                          so_dien_thoai: _soDienThoaiController.text.trim(),
                          mat_khau: _matKhauController.text.trim(),
                        ));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[400],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Đăng ký',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(child: Divider(color: Colors.grey[300])),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('Hoặc đăng ký với'),
                        ),
                        Expanded(child: Divider(color: Colors.grey[300])),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: _handleGoogleSignIn,
                        icon: Image.asset('assets/image/google_logo.png', height: 24.0, width: 29),
                        label: const Text('Đăng ký với Google'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black87,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          side: BorderSide(color: Colors.grey[300]!),
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 15),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Bạn đã có tài khoản?',
                            style: TextStyle(color: Colors.black),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => const LoginScreen()),
                              );
                            },
                            child: const Text(
                              'Hãy Đăng nhập',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tenDangNhapController.dispose();
    _hoTenController.dispose();
    _emailController.dispose();
    _soDienThoaiController.dispose();
    _matKhauController.dispose();
    _confirmMatKhauController.dispose();
    super.dispose();
  }
}