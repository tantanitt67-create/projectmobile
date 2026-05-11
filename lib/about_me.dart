import 'package:flutter/material.dart';

class AboutMePage extends StatelessWidget {
  final String username;
  final VoidCallback onLogout; 

  const AboutMePage({
    super.key, 
    required this.username, 
    required this.onLogout 
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // โปรไฟล์
            const CircleAvatar(
              radius: 60,
              backgroundColor: Colors.orange,
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 20),
            
          
            Text(
              username,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            
           
            const Text(
              'รหัสนักศึกษา: 6703364',
              style: TextStyle(fontSize: 18, color: Colors.orange),
            ),
            
            const SizedBox(height: 40), 

           
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: onLogout, 
                icon: const Icon(Icons.logout),
                label: const Text("ออกจากระบบ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}