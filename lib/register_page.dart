import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'main.dart'; 

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController(); 
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  Future<void> _register() async {
    if (_nameController.text.isEmpty ||
        _usernameController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      _showSnackBar("กรุณากรอกข้อมูลให้ครบทุกช่อง");
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnackBar("รหัสผ่านไม่ตรงกัน");
      return;
    }

    
    final url = Uri.parse('https://69f11c8ec1533dbedc9e1942.mockapi.io/users');

    try {
      
      final newUser = {
        "name": _nameController.text,
        "username": _usernameController.text,
        "password": _passwordController.text,
        "isOnline": false, 
        "role": "user"   
      };

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(newUser),
      );

      if (!mounted) return;

      if (response.statusCode == 201) {
        _showSnackBar("สมัครสมาชิกสำเร็จ! กรุณาเข้าสู่ระบบ", isSuccess: true);
        Future.delayed(const Duration(seconds: 2), () {
          Navigator.pop(context);
        });
      } else {
        _showSnackBar("เกิดข้อผิดพลาดจากเซิร์ฟเวอร์ (${response.statusCode})");
      }
    } catch (e) {
      _showSnackBar("การเชื่อมต่อล้มเหลว: กรุณาตรวจสอบอินเทอร์เน็ต");
    }
  }

  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? Colors.green : Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.orange),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("สมัครสมาชิก", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.app_registration, size: 80, color: Colors.orange),
              const SizedBox(height: 15),
              const Text("Create Account", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black87)),
              const Text("เข้าร่วมชุมชนคนรักของอร่อยปทุมธานี", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 40),

              _buildTextField(_nameController, Icons.badge_outlined, "Full Name"),
              const SizedBox(height: 15),
              _buildTextField(_usernameController, Icons.person_outline, "Username"),
              const SizedBox(height: 15),
              _buildTextField(_passwordController, Icons.lock_outline, "Password", isObscure: true),
              const SizedBox(height: 15),
              _buildTextField(_confirmPasswordController, Icons.lock_reset_outlined, "Confirm Password", isObscure: true),
              const SizedBox(height: 35),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: _register,
                  child: const Text('Sign Up', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
              
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("มีบัญชีอยู่แล้ว? เข้าสู่ระบบที่นี่", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, IconData icon, String label, {bool isObscure = false}) {
    return TextField(
      controller: controller,
      obscureText: isObscure,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.orange),
        labelText: label,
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
    );
  }
}