import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'add_food.dart'; // ใช้สำหรับการส่งฟังก์ชันรีเฟรช

class ManageFoodPage extends StatefulWidget {
  const ManageFoodPage({super.key});
  @override
  State<ManageFoodPage> createState() => _ManageFoodPageState();
}

class _ManageFoodPageState extends State<ManageFoodPage> {
  List foods = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadFoods();
  }

  Future<void> loadFoods() async {
    final res = await http.get(Uri.parse('https://69f11c8ec1533dbedc9e1942.mockapi.io/ff'));
    if (res.statusCode == 200) {
      setState(() { foods = json.decode(res.body); loading = false; });
    }
  }

  // ฟังก์ชันลบข้อมูล
  Future<void> deleteFood(String id) async {
    final res = await http.delete(Uri.parse('https://69f11c8ec1533dbedc9e1942.mockapi.io/ff/$id'));
    if (res.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("ลบร้านอาหารสำเร็จ!")));
      loadFoods(); // รีเฟรชหน้าจอทันที
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("จัดการข้อมูลร้านอาหาร"), backgroundColor: Colors.orange),
      body: loading 
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
            itemCount: foods.length,
            itemBuilder: (context, i) {
              final item = foods[i];
              return ListTile(
                leading: Image.network(item['img'], width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (c,e,s) => const Icon(Icons.restaurant)),
                title: Text(item['name']),
                subtitle: Text("Rating: ${item['rating']}"),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => deleteFood(item['id'].toString()), // ปุ่มลบ
                ),
                onTap: () {
                  // 🚩 เดี๋ยวเราจะส่งไปหน้าแก้ไขตรงนี้
                  _showEditDialog(item);
                },
              );
            },
          ),
    );
  }

  // 🚩 หน้าต่างแก้ไขข้อมูลแบบรวดเร็ว
  void _showEditDialog(Map item) {
    TextEditingController nameController = TextEditingController(text: item['name']);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("แก้ไขชื่อร้าน"),
        content: TextField(controller: nameController),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ยกเลิก")),
          ElevatedButton(
            onPressed: () async {
              await http.put(
                Uri.parse('https://69f11c8ec1533dbedc9e1942.mockapi.io/ff/${item['id']}'),
                headers: {'Content-Type': 'application/json'},
                body: jsonEncode({'name': nameController.text}),
              );
              Navigator.pop(context);
              loadFoods(); // อัพเดทข้อมูลทันที
            },
            child: const Text("อัปเดต"),
          ),
        ],
      ),
    );
  }
}