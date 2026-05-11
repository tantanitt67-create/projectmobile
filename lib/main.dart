import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'food_detail.dart';
import 'add_food.dart';
import 'about_me.dart';
import 'login.page.dart'; 

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pathum Thani Food',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.orange),
      home: const MobileFrame(child: LoginPage()), 
    );
  }
}

class MobileFrame extends StatelessWidget {
  final Widget child;
  const MobileFrame({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 450),
          decoration: const BoxDecoration(color: Colors.white),
          child: child,
        ),
      ),
    );
  }
}

class MainTabPage extends StatefulWidget {
  final String username; 
  final String userId; 
  const MainTabPage({super.key, required this.username, required this.userId}); 
  @override
  State<MainTabPage> createState() => _MainTabPageState();
}

class _MainTabPageState extends State<MainTabPage> {
  int _index = 0;
  List data = [];
  List<String> favs = [];
  bool loading = true;

  @override
  void initState() { 
    super.initState(); 
    loadData(); 
  }

  // ดึงข้อมูลจาก API
  Future<void> loadData() async {
    if (!mounted) return;
    setState(() => loading = true);
    try {
      final res = await http.get(Uri.parse('https://69f11c8ec1533dbedc9e1942.mockapi.io/ff'));
      if (res.statusCode == 200 && mounted) {
        setState(() { data = json.decode(res.body); loading = false; });
      }
    } catch (e) {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _handleLogout() async {
    try {
      await http.put(
        Uri.parse('https://69f11c8ec1533dbedc9e1942.mockapi.io/users/${widget.userId}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'isOnline': false}),
      );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const MobileFrame(child: LoginPage())), (route) => false);
    } catch (e) { debugPrint(e.toString()); }
  }

  @override
  Widget build(BuildContext context) {
    Widget grid(List items) => GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.85, crossAxisSpacing: 12, mainAxisSpacing: 12),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () async {
              // รอจนกว่าจะกลับจากหน้าดูรายละเอียดแล้วโหลดข้อมูลใหม่
              await Navigator.push(context, MaterialPageRoute(builder: (context) => MobileFrame(child: FoodDetailPage(food: item, currentUser: widget.username))));
              loadData(); 
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(children: [
                  Image.network(item['img'], height: 115, width: double.infinity, fit: BoxFit.cover, errorBuilder: (c,e,s) => Container(height: 115, color: Colors.grey[200])),
                  Positioned(right: 0, child: IconButton(
                    icon: Icon(favs.contains(item['id'].toString()) ? Icons.favorite : Icons.favorite_border, color: Colors.red), 
                    onPressed: () => setState(() => favs.contains(item['id'].toString()) ? favs.remove(item['id'].toString()) : favs.add(item['id'].toString()))
                  )),
                ]),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1),
                      Row(children: [const Icon(Icons.star, color: Colors.amber, size: 16), Text(item['rating'].toString())]),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    final pages = [
      grid(data), 
      grid(data.where((x) => favs.contains(x['id'].toString())).toList()), 
      AboutMePage(username: widget.username, onLogout: _handleLogout) 
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('คุณ ${widget.username}', style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.orange), 
            onPressed: () async {
              // ถ้าแอดมินอัพเดทข้อมูลก็จะอัพตาม
              await Navigator.push(context, MaterialPageRoute(builder: (context) => MobileFrame(child: AddFoodPage(onSuccess: loadData))));
              loadData();
            }
          )
        ],
      ),
      body: loading ? const Center(child: CircularProgressIndicator()) : pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        selectedItemColor: Colors.orange,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'หน้าแรก'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'ที่ชอบ'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'ฉัน'),
        ],
      ),
    );
  }
}