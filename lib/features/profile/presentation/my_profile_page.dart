import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../auth/presentation/login_screen.dart';
import '../../premium/presentation/premium_page.dart';
import '../presentation/about_us_page.dart';
import '../presentation/contact_us_page.dart';
import 'edit_profile_page.dart';

class MyProfilePage extends StatelessWidget {
  const MyProfilePage({super.key});

  void _logout(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );

    FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text("User not logged in")));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          // 🔄 Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ❌ Error
          if (snapshot.hasError) {
            return const Center(child: Text("Something went wrong"));
          }

          // ❌ No Data
          if (!snapshot.hasData || !snapshot.data!.exists) {
            FirebaseAuth.instance.signOut();
            return const LoginScreen();
          }

          final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};

          final firstName = data['firstName'] ?? "";
          final lastName = data['lastName'] ?? "";
          final fullName = "$firstName $lastName".trim();
          final displayName = fullName.isEmpty ? "No Name" : fullName;

          final email = data['email'] ?? user.email ?? "";
          final photoUrl = data['photoUrl'] ?? "";

          final isPremium = data['isPremium'] == true;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // 🔵 PROFILE IMAGE (UPGRADED)
                CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.blue.shade100,
                  child: ClipOval(
                    child: photoUrl.isNotEmpty
                        ? Image.network(
                            photoUrl,
                            width: 120,
                            height: 120,
                            fit: BoxFit.cover,

                            // ERROR HANDLING (important)
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.person, size: 60);
                            },

                            // LOADING PLACEHOLDER
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return const CircularProgressIndicator();
                            },
                          )
                        : const Icon(Icons.person, size: 60),
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(email, style: const TextStyle(color: Colors.grey)),

                const SizedBox(height: 10),

                // ⭐ PREMIUM BADGE
                if (isPremium)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "Premium Member ⭐",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),

                const SizedBox(height: 30),

                // 📌 ACTIONS
                _buildTile(
                  icon: Icons.edit,
                  text: "Edit Profile",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EditProfilePage(),
                      ),
                    );
                  },
                ),

                _buildTile(
                  icon: Icons.workspace_premium,
                  text: "Premium",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PremiumPage()),
                    );
                  },
                ),

                _buildTile(
                  icon: Icons.info_outline,
                  text: "About Us",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AboutUsPage()),
                    );
                  },
                ),

                _buildTile(
                  icon: Icons.support_agent,
                  text: "Contact Us",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ContactUsPage()),
                    );
                  },
                ),

                const SizedBox(height: 20),

                // 🔴 LOGOUT BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _logout(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                    child: const Text(
                      "Logout",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // 🔹 Reusable tile
  Widget _buildTile({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon),
        title: Text(text),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
