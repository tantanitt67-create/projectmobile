import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'main.dart'; 
import 'login.page.dart';


class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int totalUsers = 0;
  int totalFoods = 0;

  @override
  void initState() {
    super.initState();
    _loadAllData(); 
  }
//ข้อมูลทั้งหมด
  Future<void> _loadAllData() async {
    try {
      final usersRes = await http.get(Uri.parse('https://69f11c8ec1533dbedc9e1942.mockapi.io/users'));
      final foodsRes = await http.get(Uri.parse('https://69f11c8ec1533dbedc9e1942.mockapi.io/ff'));
      if (usersRes.statusCode == 200 && foodsRes.statusCode == 200) {
        setState(() {
          totalUsers = jsonDecode(usersRes.body).length;
          totalFoods = jsonDecode(foodsRes.body).length;
        });
      }
    } catch (e) { debugPrint(e.toString()); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Admin Dashboard", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadAllData),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context, 
                MaterialPageRoute(builder: (context) => const LoginPage()), 
                (route) => false
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSummaryCards(), 
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Align(alignment: Alignment.centerLeft, child: Text("รายชื่อสมาชิกในระบบ", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          ),
          Expanded(child: _buildUserList()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
         
          await Navigator.push(context, MaterialPageRoute(builder: (context) => ManageFoodPage(onUpdate: _loadAllData)));
          _loadAllData();
        },
        label: const Text("จัดการร้านอาหาร"),
        icon: const Icon(Icons.restaurant_menu),
        backgroundColor: Colors.orange,
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Container(
      padding: const EdgeInsets.all(16),
      height: 140,
      child: Row(
        children: [
          _cardItem("สมาชิกทั้งหมด", totalUsers.toString(), Icons.people, Colors.blue),
          const SizedBox(width: 12),
          _cardItem("ร้านอาหาร", totalFoods.toString(), Icons.store, Colors.purple),
        ],
      ),
    );
  }

  Widget _cardItem(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            FittedBox(child: Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey))),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildUserList() {
    return FutureBuilder<List<dynamic>>(
      future: http.get(Uri.parse('https://69f11c8ec1533dbedc9e1942.mockapi.io/users')).then((res) => jsonDecode(res.body)),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        return ListView.builder(
          itemCount: snapshot.data!.length,
          itemBuilder: (context, i) {
            var user = snapshot.data![i];
            bool status = user['online'] == true || user['isOnline'] == true;

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: ListTile(
                leading: CircleAvatar(child: Text(user['name'] != null ? user['name'][0] : "?")),
                title: Text(user['name'] ?? "Unknown"),
                subtitle: Text("Role: ${user['role'] ?? 'user'} | User: ${user['username'] ?? user['user'] ?? 'N/A'}"),
                trailing: Icon(
                  Icons.circle, 
                  color: status ? Colors.green : Colors.grey, 
                  size: 12
                ),
              ),
            );
          },
        );
      },
    );
  }
}

//CRUD
class ManageFoodPage extends StatefulWidget {
  final VoidCallback onUpdate;
  const ManageFoodPage({super.key, required this.onUpdate});
  @override
  State<ManageFoodPage> createState() => _ManageFoodPageState();
}

class _ManageFoodPageState extends State<ManageFoodPage> {
  List foods = [];
  
  @override
  void initState() { super.initState(); _fetchFoods(); }

  Future<void> _fetchFoods() async {
    final res = await http.get(Uri.parse('https://69f11c8ec1533dbedc9e1942.mockapi.io/ff'));
    if (res.statusCode == 200) {
      setState(() { foods = jsonDecode(res.body); });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("แก้ไข / ลบ ร้านอาหาร"), backgroundColor: Colors.orange),
      body: ListView.builder(
        itemCount: foods.length,
        itemBuilder: (context, i) {
          final item = foods[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(item['img'], width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (c,e,s) => const Icon(Icons.restaurant)),
              ),
              title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("Rating: ${item['rating']} "),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _edit(item)),
                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _delete(item['id'])),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _delete(String id) async {
    await http.delete(Uri.parse('https://69f11c8ec1533dbedc9e1942.mockapi.io/ff/$id'));
    _fetchFoods(); 
    widget.onUpdate(); 
  }

  void _edit(Map item) {
    final nameController = TextEditingController(text: item['name']);
    final imgController = TextEditingController(text: item['img']);
    final locationController = TextEditingController(text: item['location'] ?? ""); 
    final descriptionController = TextEditingController(text: item['description'] ?? "");

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("แก้ไขข้อมูลร้านอาหาร"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: "ชื่อร้าน")),
              const SizedBox(height: 10),
              TextField(controller: imgController, decoration: const InputDecoration(labelText: "URL รูปภาพ")),
              const SizedBox(height: 10),
              TextField(controller: locationController, decoration: const InputDecoration(labelText: "ลิงก์พิกัดร้าน")),
              const SizedBox(height: 10),
              TextField(
                controller: descriptionController, 
                maxLines: 3, 
                decoration: const InputDecoration(labelText: "รายละเอียดร้าน (description)"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ยกเลิก")),
          ElevatedButton(
            onPressed: () async {
              // บันทึกรายละเอียด
              await http.put(
                Uri.parse('https://69f11c8ec1533dbedc9e1942.mockapi.io/ff/${item['id']}'),
                headers: {'Content-Type': 'application/json'},
                body: jsonEncode({
                  'name': nameController.text,
                  'img': imgController.text,
                  'location': locationController.text, 
                  'description': descriptionController.text, 
                  'rating': item['rating'], 
                }),
              );
              if (!mounted) return;
              Navigator.pop(context);
              _fetchFoods(); 
              widget.onUpdate(); 
            },
            child: const Text("บันทึก"),
          )
        ],
      ),
    );
  }
}