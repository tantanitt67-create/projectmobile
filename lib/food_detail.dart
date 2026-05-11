import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class FoodDetailPage extends StatefulWidget {
  final dynamic food;
  final String currentUser;

  const FoodDetailPage({
    super.key,
    required this.food,
    required this.currentUser,
  });

  @override
  State<FoodDetailPage> createState() => _FoodDetailPageState();
}

class _FoodDetailPageState extends State<FoodDetailPage> {
  final commentCon = TextEditingController();
  int userRating = 5;
  List reviews = [];

  //เก็บข้อมูลร้านอาหารที่จะอัปเดต API
  late dynamic currentFood;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    currentFood = widget.food;
    loadReviews();
    refreshFoodData(); //ดึงข้อมูลล่าสุดจากAPIทันที
  }

  // ข้อมูลหลังอัพเดท
  Future<void> refreshFoodData() async {
    try {
      final res = await http.get(
        Uri.parse(
          'https://69f11c8ec1533dbedc9e1942.mockapi.io/ff/${widget.food['id']}',
        ),
      );
      if (res.statusCode == 200 && mounted) {
        setState(() {
          currentFood = json.decode(res.body);
        });
      }
    } catch (e) {
      debugPrint("Error refreshing food: $e");
    }
  }

  Future<void> loadReviews() async {
    final prefs = await SharedPreferences.getInstance();
    final String? allReviewsString = prefs.getString('saved_reviews');
    if (allReviewsString != null) {
      Map<String, dynamic> allReviewsMap = jsonDecode(allReviewsString);
      if (mounted) {
        setState(() {
          reviews = allReviewsMap[widget.food['id'].toString()] ?? [];
        });
      }
    }
  }

  Future<void> saveReview(Map newReview) async {
    final prefs = await SharedPreferences.getInstance();
    final String? allReviewsString = prefs.getString('saved_reviews');
    Map<String, dynamic> allReviewsMap = allReviewsString != null
        ? jsonDecode(allReviewsString)
        : {};

    String shopId = widget.food['id'].toString();
    List shopReviews = List.from(allReviewsMap[shopId] ?? []);
    shopReviews.add(newReview);
    allReviewsMap[shopId] = shopReviews;

    await prefs.setString('saved_reviews', jsonEncode(allReviewsMap));
    await loadReviews();
  }

  @override
  Widget build(BuildContext context) {
    //ใช้ข้อมูลcurrentFoodเพื่อให้ข้อมูลอัปเดตตาม API
    String ratingText = currentFood['rating']?.toString() ?? '0.0';

    return Scaffold(
      appBar: AppBar(
        title: Text(currentFood['name'] ?? 'รายละเอียด'),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.orange),
            onPressed: refreshFoodData, // กดเพื่อดึงข้อมูลใหม่
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              currentFood['img'] ?? '',
              width: double.infinity,
              height: 250,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(
                height: 250,
                color: Colors.grey[200],
                child: const Icon(Icons.image_not_supported),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          currentFood['name'] ?? '',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              ratingText,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Text(
                    currentFood['description'] ?? 'ไม่มีรายละเอียด',
                    style: const TextStyle(fontSize: 16, color: Colors.black87),
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final urlString = currentFood['location'] ?? '';
                        if (urlString.isNotEmpty) {
                          final url = Uri.parse(urlString);
                          if (await canLaunchUrl(url)) {
                            await launchUrl(
                              url,
                              mode: LaunchMode.externalApplication,
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.map_outlined),
                      label: const Text("เปิดพิกัด Google Maps"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                  const Divider(height: 50),

                  Text(
                    "รีวิวของร้าน ${currentFood['name']}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),

                  if (reviews.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          "ยังไม่มีรีวิวสำหรับร้านนี้",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),

                  ...reviews
                      .map(
                        (r) => Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Colors.orange,
                              child: Icon(Icons.person, color: Colors.white),
                            ),
                            title: Text(
                              r['user'] ?? 'Anonymous',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(r['msg'] ?? ''),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 16,
                                ),
                                Text(" ${r['star']}"),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            5,
                            (index) => IconButton(
                              icon: Icon(
                                index < userRating
                                    ? Icons.star
                                    : Icons.star_border,
                                color: Colors.amber,
                                size: 30,
                              ),
                              onPressed: () =>
                                  setState(() => userRating = index + 1),
                            ),
                          ),
                        ),
                        TextField(
                          controller: commentCon,
                          decoration: InputDecoration(
                            hintText: "แชร์ความอร่อยของร้านนี้...",
                            suffixIcon: IconButton(
                              icon: const Icon(
                                Icons.send,
                                color: Colors.orange,
                              ),
                              onPressed: () {
                                if (commentCon.text.isNotEmpty) {
                                  saveReview({
                                    "user": widget.currentUser,
                                    "msg": commentCon.text,
                                    "star": userRating,
                                  });
                                  commentCon.clear();
                                  FocusScope.of(context).unfocus();
                                }
                              },
                            ),
                            fillColor: Colors.white,
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
