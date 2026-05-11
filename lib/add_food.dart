import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddFoodPage extends StatefulWidget {
  final VoidCallback onSuccess;
  const AddFoodPage({super.key, required this.onSuccess});

  @override
  State<AddFoodPage> createState() => _AddFoodPageState();
}

class _AddFoodPageState extends State<AddFoodPage> {
 
  final nameController = TextEditingController();
  final imgController = TextEditingController();
  final descController = TextEditingController();
  final locationController = TextEditingController(); 

  bool isSaving = false;

  Future<void> addData() async {
    if (nameController.text.isEmpty || imgController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณากรอกชื่อร้านและลิงก์รูปภาพ')),
      );
      return;
    }

    setState(() => isSaving = true);

    try {//บันทึกข้อมูลร้านไปยังAPI
      final response = await http.post(
        Uri.parse('https://69f11c8ec1533dbedc9e1942.mockapi.io/ff'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": nameController.text,
          "img": imgController.text,
          "description": descController.text,
          "rating": "4.5", 
          "location": locationController.text.isEmpty 
              ? "https://www.google.com/maps" 
              : locationController.text, // ส่งค่าพิกัดไปAPI
        }),
      );

      if (response.statusCode == 201) {
        widget.onSuccess();
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('เพิ่มร้านอาหารใหม่', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView( 
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTextField(nameController, 'ชื่อร้าน', Icons.restaurant),
            const SizedBox(height: 16),
            _buildTextField(imgController, 'ลิงก์รูปภาพ (URL)', Icons.image),
            const SizedBox(height: 16),
            _buildTextField(descController, 'คำอธิบาย/รายละเอียด', Icons.description, maxLines: 3),
            const SizedBox(height: 16),
        //พิกัดร้านที่จะเพิ่ม
            _buildTextField(locationController, 'ลิงก์พิกัด Google Maps', Icons.location_on, hint: 'คัดลอกลิงก์จาก Google Maps มาวาง'),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: isSaving ? null : addData,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 2,
              ),
              child: isSaving 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('บันทึกข้อมูลร้านอาหาร', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }

  
  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {int maxLines = 1, String? hint}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.orange),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.orange, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }
}