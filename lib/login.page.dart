import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'register_page.dart';
import 'main.dart';
import 'admin_dashboard.dart'; 

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  Future<void> _login() async {
    final url = Uri.parse('https://69f11c8ec1533dbedc9e1942.mockapi.io/users');

    try {
      final response = await http.get(url);
      if (!mounted) return;

      if (response.statusCode == 200) {
        List<dynamic> users = jsonDecode(response.body);

        var user = users.firstWhere(
          (u) =>
              u['username'].toString() == _usernameController.text &&
              u['password'].toString() == _passwordController.text,
          orElse: () => null,
        );

        if (user != null) {
          // อัพเดทสถานะ
          await http.put(
            Uri.parse('$url/${user['id']}'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'isOnline': true}),
          );
//ถ้าเป็นแอดมินจะไปหน้าเเดชบอด
          if (user['role'] == 'admin') {
            _showSnackBar("โหมดแอดมิน: ยินดีต้อนรับคุณ ${user['name']}");
            
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const AdminDashboard()),
            );
          } else {
            _showSnackBar("ยินดีต้อนรับคุณ ${user['name']}");
            
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => MobileFrame(
                  child: MainTabPage(
                    username: user['username'], 
                    userId: user['id'].toString(), // Logout
                  ),
                ),
              ),
            );
          }
        } else {
          _showSnackBar("ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง");
        }
      }
    } catch (e) {
      _showSnackBar("การเชื่อมต่อล้มเหลว");
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.orange),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  shape: BoxShape.circle,
                ),
                child: Image.network(
                  'https://inwfile.com/s-j/f5oy1w.jpg',
                  width: 80,
                  errorBuilder: (c, e, s) => const Icon(
                    Icons.fastfood,
                    size: 50,
                    color: Colors.orange,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Pathum Thani Food",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
              const Text(
                "เข้าสู่ระบบเพื่อเริ่มจัดการระบบ",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _usernameController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.person_outline, color: Colors.orange),
                  labelText: 'Username',
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.orange),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline, color: Colors.orange),
                  labelText: 'Password',
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Colors.orange),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: _login,
                  child: const Text('Login', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RegisterPage()),
                ),
                child: const Text(
                  "ยังไม่มีบัญชี? สมัครสมาชิกที่นี่",
                  style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}