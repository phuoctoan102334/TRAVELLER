import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class AddFriendScreen extends StatelessWidget {
  const AddFriendScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Image.asset("assets/images/Search Friend.png", height: 16),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              height: 45,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(25)),
              child: const Row(
                children: [
                  Icon(Icons.search, color: Colors.grey, size: 20),
                  SizedBox(width: 10),
                  Text("Search contact", style: TextStyle(color: Colors.grey, fontSize: 14)),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                _buildFriendItem("Tuan Tran", "assets/images/Tuan Tran.png"),
                _buildFriendItem("Emmy", "assets/images/Emmy.png"),
                _buildFriendItem("Khai Ho", "assets/images/Guide Modal-2.png"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFriendItem(String name, String avatar) {
    return ListTile(
      leading: CircleAvatar(backgroundImage: AssetImage(avatar)),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(15)),
        child: const Text("ADD", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
